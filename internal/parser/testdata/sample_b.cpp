class A { public: int m(int x) { return m(x); } };
int A::n() { int *p = new int(3); auto l = [](int y) { return y; }; return 0; }
namespace ns { int in_ns; const int fixed = 1; }
namespace { int in_anon; }
namespace outer { namespace inner { int nested; } }
extern "C" { int in_extern_c; }
