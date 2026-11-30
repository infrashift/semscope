class A { public: int m(int x) { return m(x); } };
int A::n() { int *p = new int(3); auto l = [](int y) { return y; }; return 0; }
namespace ns { int in_ns; const int fixed = 1; }
namespace { int in_anon; }
namespace outer { namespace inner { int nested; } }
extern "C" { int in_extern_c; }
class Counter { static int hits; static const int cap = 4; static constexpr int step = 1; static int reset(int); int own; };
struct Table { static int (*hook)(int); static inline int rows = 0; };
constexpr int limit = 8;
