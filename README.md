# Patches for stable-diffusion.cpp on AIX

Unofficial patches that make [stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp) build and run on AIX (64-bit, big endian), so that images can be generated on AIX itself. They read the usual little-endian model files directly, and use the Matrix-Multiply Assist (MMA) instructions of POWER10 and later.

This is part of a personal project to port modern software to AIX, using AI. The full list is at [porting-to-aix-with-ai](https://github.com/okajimamas/porting-to-aix-with-ai).

- Base: stable-diffusion.cpp `bebb0a4509292fc20014e7a8d1a980a65f442a07`
- ggml: `b9f0f9d86200025a4118a83cf6e8174c7a43b8cf` of [leejet/ggml](https://github.com/leejet/ggml), the submodule of that version

There is no warranty and no support. This repository is not affiliated with or endorsed by IBM, the stable-diffusion.cpp project or the ggml project.

## Why this exists

I like AIX, and it made me sad that there is not a single supported web browser for it. So I decided to see modern software running on AIX, using AI.

This is an experimental project, not a polished or production-ready port, and it has only been tested lightly. If you use AIX, I hope it saves you some time.

## Credits

stable-diffusion.cpp is the work of leejet and its [contributors](https://github.com/leejet/stable-diffusion.cpp/graphs/contributors). ggml is the work of Georgi Gerganov and the ggml authors, a community of many contributors ([AUTHORS](https://github.com/ggml-org/llama.cpp/blob/master/AUTHORS)). Thank you for building them and for sharing them under a license that makes ports like this possible. The credit for the software belongs to them. This repository only adds what is needed to run it on AIX, and more use of MMA.

These parts come from other people. The patches change or port them:

| Part | Origin |
|---|---|
| `llamafile/sgemm.cpp`, with the MMA kernels it already had | llamafile, by Justine Tunney and Mozilla, and later llama.cpp contributors |
| The tiled kernels in `ggml-cpu/tiled/` and their design | llama.cpp contributors |
| The method of the vector exp in `ggml/0006` | the versions for other CPUs in ggml, adapted there from Arm Optimized Routines (Copyright Arm Limited) |

Mistakes in the patches are mine. **Please report problems with this port here, not to the stable-diffusion.cpp or ggml projects.**

## How this was made

The code was written by [Claude Code](https://claude.com/claude-code), the AI coding tool of Anthropic, and directed by okajimamas. That covers the changes in all patches, `compat/malloc0.c`, the scripts and these documents. It does not cover the parts listed under Credits.

The patches `ggml/0001` to `ggml/0023` were first made for llama.cpp. They are the ggml parts of [patches-for-llama-cpp-on-aix](https://github.com/okajimamas/patches-for-llama-cpp-on-aix), adjusted to this version of ggml.

Please review the code before you rely on it.

## Build

You need Clang 22 and libc++ 22 for AIX, CMake, Ninja and Git. None of these is included here. The build also links one small object file from [compat/](compat/README.md).

```sh
P=/path/to/patches-for-stable-diffusion-cpp-on-aix
git clone https://github.com/leejet/stable-diffusion.cpp
cd stable-diffusion.cpp
git checkout bebb0a4509292fc20014e7a8d1a980a65f442a07
git submodule update --init ggml
for p in $P/patches/sd/*.patch; do git apply "$p" || break; done
for p in $P/patches/ggml/*.patch; do git -C ggml apply "$p" || break; done

/opt/llvm-22/bin/clang -maix64 -O2 -fno-builtin -ffunction-sections -c $P/compat/malloc0.c -o malloc0.o
export LIBCXX=/path/to/libcxx-22 MALLOC0_OBJ=$PWD/malloc0.o
. $P/scripts/env.sh
$P/scripts/configure.sh . build
ninja -C build sd-cli
```

`$P` must be an absolute path. If Clang is not in `/opt/llvm-22`, change the path above and set `LLVM` to its directory before you run `configure.sh`.

`env.sh` sets `OBJECT_MODE=64` for the shell. Without it, `ninja` makes empty libraries and the link fails. The build prints compiler warnings, a linker warning about TOC overflow and a note that `pnpm` was not found. `sd-cli` is still built.

The program is compiled for POWER10 and does not run on older processors.

## Models

No models are included here. These files were used for the test, about 9 GB together:

| File | From |
|---|---|
| `flux-2-klein-4b-Q8_0.gguf` | [leejet/FLUX.2-klein-4B-GGUF](https://huggingface.co/leejet/FLUX.2-klein-4B-GGUF) |
| `Qwen3-4B-Q8_0.gguf` | [unsloth/Qwen3-4B-GGUF](https://huggingface.co/unsloth/Qwen3-4B-GGUF) |
| `full_encoder_small_decoder.safetensors` | [black-forest-labs/FLUX.2-small-decoder](https://huggingface.co/black-forest-labs/FLUX.2-small-decoder) |

Use the files as they are. The byte order is changed in memory while a model is loaded, so no converted copy is needed. Models have their own licenses. Read them before use.

## Run

```sh
LDR_CNTRL=DATAPSIZE=64K@TEXTPSIZE=64K@STACKPSIZE=64K@SHMPSIZE=64K \
AIXTHREAD_STK=8388608 GGML_AIX_SMT_SLOTS=2 \
  build/bin/sd-cli -t 10 \
  --diffusion-model flux-2-klein-4b-Q8_0.gguf --llm Qwen3-4B-Q8_0.gguf \
  --vae full_encoder_small_decoder.safetensors \
  --steps 4 --cfg-scale 1 --sampling-method euler --attn-type off,diffusion=flash -W 512 -H 512 -s 42 \
  -p "a photo of a red fox sitting in a snowy forest, morning light" -o fox.png
```

- `LDR_CNTRL` selects 64 KB pages for this process.
- `AIXTHREAD_STK` sets a thread stack of 8 MB, because the default on AIX is small.
- `GGML_AIX_SMT_SLOTS=2` binds each thread to the third logical CPU of an SMT8 core, one thread per core. Set `-t` to the number of cores or less. With more threads than that, nothing is bound. `GGML_AIX_SMT_SLOTS=2,3` allows two threads per core, which was faster on a machine with 48 cores.
- `--attn-type off,diffusion=flash` uses flash attention for the diffusion model.
- `GGML_CPU_TILED_MM=0` turns off the tiled kernels, to compare results.

Check the free memory before you load a large model. `ulimit -d` limits what the process can take.

## Patches

`patches/sd` applies to stable-diffusion.cpp, `patches/ggml` to its `ggml` directory. Apply them in order.

| Patch | Content |
|---|---|
| `sd/0001` | Reads little-endian GGUF and safetensors files on a big-endian machine |
| `ggml/0001` | Fixes for AIX, big endian and Clang, including wrong results |
| `ggml/0002` | MMA kernels for the K-quant and IQ types and for `MUL_MAT_ID`. Fixes wrong big-endian results for Q5_K, IQ1_S and IQ3 |
| `ggml/0003` | Lower SMT priority for threads that wait. The effect was not confirmed |
| `ggml/0004`, `0005` | Reworked kernels and unpacking for the K-quant and IQ types |
| `ggml/0006` | Vector exp for sigmoid, silu and softmax. `RMS_NORM` runs on all threads |
| `ggml/0007`, `0010` | Mixture-of-experts models: work in small groups, MMA for Q8_0 weights |
| `ggml/0008` | MMA for the matrix multiply of flash attention |
| `ggml/0009` | Q8_0 and Q4_0: reuse of packed weights, MMA for uneven sizes |
| `ggml/0011` | Binding of threads to logical CPUs on AIX, with `bindprocessor` |
| `ggml/0013` | The method of 0009 for BF16 and F16 |
| `ggml/0014` | The `ggml` part of a fix for draft models in llama.cpp |
| `ggml/0015` | Smaller work units for several operations, among them F32 matrix multiply and type conversion |
| `ggml/0016`, `0018` | Small ops run on one thread without a barrier between them. Barrier in groups of 8 threads. 0018 corrects the limit set in 0016 |
| `ggml/0017` | 128-byte cache lines on POWER |
| `ggml/0019` | Vector code for the preparation of flash attention and for F16 conversion |
| `ggml/0020` | MMA for flash attention with lists of K/V rows |
| `ggml/0021` | Fewer page faults on AIX: touch the compute buffer early. Its `pread` part is used only by llama.cpp |
| `ggml/0022` | `GATED_DELTA_NET` in blocks of 16 tokens with MMA, vector sigmoid |
| `ggml/0023` | Less packing and an even split of the MMA matrix multiplies |
| `ggml/0024` | `GGML_AIX_SMT_SLOTS`, for programs that have no options to bind threads |

The numbers are those of the llama.cpp repository. 0012 is missing because it only changes llama.cpp. Some patches are for language models. They are included because the tested build had them.

## What was tested

On AIX 7.3 TL4, with Clang 22.1.8:

- the build steps in this README, on one POWER11 machine
- text to image with FLUX.2 klein 4B and the files above, at 512x512, with the program from that build
- images at 1024x1024 on that machine
- images at 512x512 on a second POWER11 machine, with a program from an earlier build of the same source

Before that, the code was compiled with GCC for big-endian Linux and run under emulation, where Stable Diffusion 1.5 also gave an image close to that of the x86 build.

The [llama.cpp repository](https://github.com/okajimamas/patches-for-llama-cpp-on-aix/tree/main/tests) has small checks for the changed ggml operations.

## Known limits

- Little-endian model files with IQ quantization are not converted and stop with an error.
- Writing model files (the `convert` mode) was not adapted to big endian. Do not use it.
- Files whose byte order is changed cannot be used through a memory mapping. The tensors are read into memory.
- WebP, WebM and OpenSSL are turned off in the build.
- Not tested: `sd-server`, video, image editing, LoRA, `.ckpt` files, other models, other sizes, other POWER processors.
- Some patches also change code that other CPUs use.

## License

MIT, the same as stable-diffusion.cpp and ggml. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

IBM, AIX, Power, POWER10 and POWER11 are trademarks of International Business Machines Corporation, registered in many jurisdictions worldwide. Other names may be trademarks of their owners.
