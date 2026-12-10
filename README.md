# mlkit

A [QBNex](https://github.com/thirawat27/QBNex) package for machine learning in BASIC:
tensors with autograd, neural networks, classic machine learning, ONNX, images and
computer vision, and language models (on this computer or an online service), with
GPU compute through wgpu (Vulkan, Metal or DirectX 12).

```text
qbit install mlkit
```

Update it with `qbit update mlkit`. In a project (a folder with `qbnex.toml`; `qbit init` makes
one), `qbit install mlkit` also pins the version in `qbnex.lock`, so every computer builds with the
same one. More packages: [qbit registry](https://github.com/thirawat27/qbit-registry).

| Module | What |
| --- | --- |
| `tensor` | N-dimensional arrays like NumPy, autograd like PyTorch, GPU training |
| `nn` | Layers (also RNN, LSTM, GRU), losses, optimizers, training, safetensors |
| `ml` | Classic machine learning like scikit-learn |
| `onnx` | Models exported as ONNX |
| `vision` | Images and computer vision; YOLO object detection |
| `llm` | Tokenizers, GPT training, Hugging Face and GGUF models, text generation |
| `ai` | The `AI` TYPE: chat with a local model or an online service |
| `dfai` | Data frames to and from tensors (needs the [dataframe](https://github.com/thirawat27/dataframe) package) |

```basic
'$IMPORT:'tensor'
a = Tensor_From("[[1, 2], [3, 4]]")
Tensor_Print Tensor_MatMul(a, a)
```

```basic
'$IMPORT:'ai'
DIM bot AS AI
bot.Use "qwen-0.5b"
bot.Say "Hello!"
```

A program that imports these modules needs the library next to it
(`qb_mlkit.dll`, `libqb_mlkit.so` or `libqb_mlkit.dylib`); `qb` copies it there
when it builds the program. Every function is described in the
[module reference](https://github.com/thirawat27/QBNex/blob/main/docs/manual/en/stdlib.md#tensor) (the sections tensor to ai).
More programs are in [examples](examples).

## Layout

| Path | What |
| --- | --- |
| `bas/` | The BASIC modules |
| `ml/` | The Rust library `qb-ml`: tensors, autograd, models, GPU kernels |
| `src/` | The crate `qb-mlkit`, which builds `qb-ml` into the package's library |
| `tests/cases/` | Programs with their expected output, run by CI with QBNex |
| `examples/` | Programs to try |

## Building and testing

```text
cargo build --release
cargo test --workspace
```

To try a change with QBNex, copy the library into `lib/<system>/` (for example
`lib/windows-x64/qb_mlkit.dll`) and install the folder: `qbit install .`

A tag `v<version>` that matches `package.toml` makes the release: the
[release workflow](.github/workflows/release.yml) builds the library on Windows,
Linux and macOS and attaches one zip per system, and the
[registry](https://github.com/thirawat27/qbit-registry) bot lists it.

## License

GPL-3.0-or-later ([LICENSE](LICENSE)), with the QBNex Compiled Program Exception
([LICENSE-EXCEPTION.txt](LICENSE-EXCEPTION.txt)): a program you write that imports mlkit is
yours, and you may license and sell it under any terms without publishing its source.

The Rust crates the library is built from are
listed in [NOTICE-THIRD-PARTY.txt](NOTICE-THIRD-PARTY.txt) (`python scripts/third_party.py`
writes it again).
