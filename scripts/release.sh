#!/bin/sh
# release.sh builds the static Linux release binaries of a Go program that
# links libztree.a through cgo. It also writes the SHA-256 sums.
# semscope and lexiscope keep the same copy of this file.
#
# Usage: release.sh NAME
#   NAME is the program: the code is in ./cmd/NAME.
#
# The environment gives these values. The release target of the make files
# sets them:
#   VERSION    the release version, for example v0.3.0 (required)
#   LDFLAGS    the -X flags of the version package (required)
#   ZTREE_DIR  the ztree checkout (required)
#   ZTREE_REF  the ztree commit to build (default HEAD)
#   GO, ZIG    the tools (default go and zig)
#   OUT        the output directory (default dist)
#
# The script does not change the ztree checkout or go.mod. It exports
# ZTREE_REF into .release/ and points a copy of go.mod there. The path
# .release/ is fixed and the replace path is relative, so two builds of one
# commit in one checkout record the same paths.
set -eu

name=${1:?usage: release.sh NAME}
: "${VERSION:?set VERSION, for example VERSION=v0.3.0}"
: "${LDFLAGS:?set LDFLAGS}"
: "${ZTREE_DIR:?set ZTREE_DIR}"
ZTREE_REF=${ZTREE_REF:-HEAD}
GO=${GO:-go}
ZIG=${ZIG:-zig}
OUT=${OUT:-dist}

case "$VERSION" in
*-* | *+*)
	echo "release: VERSION must be vMAJOR.MINOR.PATCH, not '$VERSION'" >&2
	exit 1
	;;
v[0-9]*.[0-9]*.[0-9]*) ;;
*)
	echo "release: VERSION must be vMAJOR.MINOR.PATCH, not '$VERSION'" >&2
	exit 1
	;;
esac
if [ ! -d "./cmd/$name" ]; then
	echo "release: ./cmd/$name does not exist" >&2
	exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
	echo "release: the work tree has changes. Commit them first." >&2
	exit 1
fi

ztree_commit=$(git -C "$ZTREE_DIR" rev-parse --short "$ZTREE_REF^{commit}")
tmp=.release
rm -rf "$tmp"
trap 'rm -rf "$tmp"' EXIT INT TERM
mkdir -p "$tmp/ztree"
git -C "$ZTREE_DIR" archive "$ztree_commit" | tar -x -C "$tmp/ztree"
# go build -modfile=X.mod reads the sums from X.sum.
cp go.mod "$tmp/release.mod"
cp go.sum "$tmp/release.sum"
"$GO" mod edit -modfile="$tmp/release.mod" \
	-replace "github.com/infrashift/ztree/bindings/go=./$tmp/ztree/bindings/go"

rm -rf "$OUT"
mkdir -p "$OUT"
# zig cc finds the GCC of the host and warns about its libstdc++. cgo makes
# the warning an error, so turn it off. The target is musl, not that GCC.
export CGO_ENABLED=1 GOOS=linux
export CGO_CFLAGS="-O2 -g0 -Wno-unknown-warning-option -Wno-gcc-install-dir-libstdcxx"
for pair in amd64:x86_64-linux-musl arm64:aarch64-linux-musl; do
	arch=${pair%%:*}
	target=${pair#*:}
	echo "release: $name-linux-$arch ($target)"
	(cd "$tmp/ztree" && "$ZIG" build lib --release -Dtarget="$target")
	# -s -w strip the Go symbols. -extldflags -s strips the C symbols too.
	GOARCH=$arch CC="$ZIG cc -target $target" CXX="$ZIG c++ -target $target" \
		"$GO" build -modfile="$tmp/release.mod" -trimpath \
		-ldflags "-s -w -linkmode external -extldflags '-static -s' $LDFLAGS" \
		-o "$OUT/$name-linux-$arch" "./cmd/$name"
done

(cd "$OUT" && sha256sum "$name-linux-amd64" "$name-linux-arm64" >"$name-SHA256SUMS")
if [ "$(uname -m)" = x86_64 ]; then
	"$OUT/$name-linux-amd64" --version
fi
echo "release: wrote $OUT/ for $name $VERSION with ztree $ztree_commit"
cat "$OUT/$name-SHA256SUMS"
