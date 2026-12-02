#!/bin/sh
# release.sh builds the static Linux release binaries of a Go program that
# links libztree.a through cgo. It copies LICENSE, writes
# THIRD-PARTY-NOTICES and writes the SHA-256 sums of these files.
# semscope and lexiscope keep the same copy of this file.
#
# THIRD-PARTY-NOTICES gives the license of each part of a binary that the
# program does not own: the Go standard library, each Go module that
# "go version -m" lists, ztree and its grammars, the Zig standard library
# and musl. Each file in third_party/notices/ adds a section too: its first
# line is the title and the remainder is the text.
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
if [ ! -s LICENSE ]; then
	echo "release: $name has no LICENSE file" >&2
	exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
	echo "release: the work tree has changes. Commit them first." >&2
	exit 1
fi

ztree_commit=$(git -C "$ZTREE_DIR" rev-parse --short "$ZTREE_REF^{commit}")
tmp=.release
rm -rf "$tmp"
# A failed release removes dist/ too, so no part of it can go out.
cleanup() {
	status=$?
	rm -rf "$tmp"
	if [ "$status" -ne 0 ]; then
		rm -rf "$OUT"
	fi
}
trap cleanup EXIT
trap 'exit 130' INT TERM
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

rule=$(printf '%078d' 0 | tr 0 =)

# section TITLE FILE writes one section of the notices.
section() {
	if [ ! -s "$2" ]; then
		echo "release: the license file $2 does not exist or is empty" >&2
		exit 1
	fi
	printf '%s\n%s\n%s\n\n' "$rule" "$1" "$rule"
	cat "$2"
	printf '\n'
}

# license_in DIR prints the path of the license file of a module or a
# grammar. It stops if DIR has none.
license_in() {
	for f in "$1"/*; do
		case "${f##*/}" in
		[Ll][Ii][Cc][Ee][Nn][CcSs][Ee] | [Ll][Ii][Cc][Ee][Nn][CcSs][Ee][.-]* | [Cc][Oo][Pp][Yy][Ii][Nn][Gg] | [Cc][Oo][Pp][Yy][Ii][Nn][Gg][.-]*)
			echo "$f"
			return 0
			;;
		esac
	done
	echo "release: no license file in $1" >&2
	exit 1
}

# notices BINARY writes THIRD-PARTY-NOTICES for the binary to stdout.
notices() {
	"$GO" version -m "$1" >"$tmp/buildinfo"
	# Each line: the module path and version, then the replacement if any.
	awk '$1 == "dep" { if (p != "") print p; p = $2 " " $3 }
		$1 == "=>" { p = p " " $2 " " $3 }
		END { if (p != "") print p }' "$tmp/buildinfo" >"$tmp/deps"
	zig_lib=$("$ZIG" env | sed -n 's/^ *\.lib_dir = "\(.*\)",$/\1/p')
	modcache=$("$GO" env GOMODCACHE)

	echo "THIRD-PARTY-NOTICES for the $name $VERSION release binaries"
	echo
	echo "LICENSE gives the license of $name."
	echo "Each binary also contains the code below. Each section gives the"
	echo "license and the copyright notice of one part."
	echo
	section "The Go standard library and runtime ($(awk 'NR == 1 { print $2 }' "$tmp/buildinfo"))" \
		"$("$GO" env GOROOT)/LICENSE"
	while read -r path version rpath rversion; do
		case "$path" in
		github.com/infrashift/ztree/*) continue ;; # the ztree section below
		esac
		if [ -n "${rpath:-}" ]; then
			case "$rpath" in
			.* | /*)
				echo "release: $path has the local replacement $rpath" >&2
				exit 1
				;;
			esac
			path=$rpath version=$rversion
		fi
		esc=$(printf '%s' "$path" | sed 's/[[:upper:]]/!&/g' | tr '[:upper:]' '[:lower:]')
		lic=$(license_in "$modcache/$esc@$version")
		section "$path $version" "$lic"
	done <"$tmp/deps"
	section "ztree $ztree_commit (libztree.a)" "$tmp/ztree/LICENSE"
	for g in "$tmp/ztree/third_party/grammars"/*/; do
		g=${g%/}
		lic=$(license_in "$g")
		section "ztree $ztree_commit: the Tree-sitter grammar third_party/grammars/${g##*/} (libztree.a)" "$lic"
	done
	section "The Zig standard library and compiler-rt (Zig $("$ZIG" version), libztree.a)" "$zig_lib/../LICENSE"
	section "musl libc (static link, from Zig $("$ZIG" version))" "$zig_lib/libc/musl/COPYRIGHT"
	for n in third_party/notices/*; do
		[ -f "$n" ] || continue
		tail -n +2 "$n" >"$tmp/notice"
		section "$(head -n 1 "$n")" "$tmp/notice"
	done
}

notices "$OUT/$name-linux-amd64" >"$OUT/THIRD-PARTY-NOTICES"
cp LICENSE "$OUT/LICENSE"
(cd "$OUT" && sha256sum "$name-linux-amd64" "$name-linux-arm64" THIRD-PARTY-NOTICES LICENSE >"$name-SHA256SUMS")
if [ "$(uname -m)" = x86_64 ]; then
	"$OUT/$name-linux-amd64" --version
fi
echo "release: wrote $OUT/ for $name $VERSION with ztree $ztree_commit"
cat "$OUT/$name-SHA256SUMS"
