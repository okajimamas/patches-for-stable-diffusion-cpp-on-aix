# Third-party notices

This repository contains patches, not a copy of stable-diffusion.cpp or ggml. The patches quote and change upstream code, so the upstream notices apply to those parts.

## stable-diffusion.cpp

`patches/sd` changes files of stable-diffusion.cpp: MIT License, Copyright (c) 2023 leejet. The full text is in [LICENSE](LICENSE). `src/model_io/byte_order.h` is a new file of this port.

## ggml / llama.cpp

`patches/ggml` changes files of ggml: MIT License, Copyright (c) 2023-2026 The ggml authors. The full text is in [LICENSE](LICENSE).

## ggml/src/ggml-cpu/llamafile/sgemm.cpp

The patches 0001, 0009, 0010, 0013, 0015 and 0023 in `patches/ggml` change this file. Its notice:

```
Copyright 2024 Mozilla Foundation

Permission is hereby granted, free of charge, to any person obtaining
a copy of this software and associated documentation files (the
"Software"), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be
included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS
BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Arm Optimized Routines

The POWER version of `ggml_v_expf` in `patches/ggml/0006` is a port of the versions for other CPUs in `ggml/src/ggml-cpu/vec.h`. Those are marked "adapted from arm limited optimized routine", and the port keeps that comment. The method and the constants are those of `expf` for Advanced SIMD in [Arm Optimized Routines](https://github.com/ARM-software/optimized-routines), which is licensed under "MIT OR Apache-2.0 WITH LLVM-exception". It is used here under the MIT License:

```
Copyright (c) 2019-2026, Arm Limited.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
