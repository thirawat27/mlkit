//! The native library of the mlkit package (`qb_mlkit.dll`, `libqb_mlkit.so`, `libqb_mlkit.dylib`).
//!
//! Every `qb_ml_*` function of qb-ml is an `extern "C"` function with an unmangled name, and
//! a cdylib exports those of the crates it links: the package's BASIC modules reach them with
//! `DECLARE DYNAMIC LIBRARY "qb_mlkit"`. The tensors, models and the GPU live in this library,
//! so a program that does not import the package carries none of it.

pub use qb_ml;

/// The version of the package interface this library keeps (package.toml `abi`).
#[unsafe(no_mangle)]
pub extern "C" fn qb_mlkit_abi() -> i32 {
    1
}
