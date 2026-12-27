# malloc(0)

On AIX, `malloc(0)` returns NULL by default. Code that takes NULL for "out of memory" then fails on empty allocations. `malloc0.c` sends the allocation calls of a program to the variants in the AIX libc that return a unique pointer for zero bytes. The names are hidden, so other modules in the process are not affected.

```sh
/opt/llvm-22/bin/clang -maix64 -O2 -fno-builtin -ffunction-sections -Wall -c compat/malloc0.c -o malloc0.o
```

`-fno-builtin` is required. Give the path of the object file to `scripts/configure.sh` in `MALLOC0_OBJ`. It is linked into every executable of the build.
