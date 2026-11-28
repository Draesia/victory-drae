//! The D3D12 Agility SDK: a newer D3D12 runtime loaded from beside `victory.exe`.
//!
//! Every translated shader indexes the view and sampler heaps directly
//! (Shader Model 6.6, root signature flags `CBV_SRV_UAV_HEAP_DIRECTLY_INDEXED`
//! and `SAMPLER_HEAP_DIRECTLY_INDEXED`). The runtime that comes with Windows 10
//! (D3D12Core 10.0.19041) refuses those flags ("Unsupported bit-flag set"), so
//! no host pipeline is made and the title soon reads a pipeline it never got.
//!
//! `d3d12.dll` looks for these two exports in the process's executable. When
//! `D3D12\D3D12Core.dll` beside the executable is the version named here, it is
//! loaded instead of the system's; when it is missing, or the system's runtime is
//! newer (Windows 11), the system's is used, so the exports are harmless there.
//! `Get-D3D12-Agility.cmd` fetches the runtime from Microsoft's NuGet package.
//! The linker is told to export them in `build.rs`.

/// The Agility SDK release `D3D12\D3D12Core.dll` must be: 1.620.2 is 620.
/// Keep it equal to `$Version` in `scripts/get-d3d12-agility.ps1`.
#[unsafe(no_mangle)]
#[used]
pub static D3D12SDKVersion: u32 = 620;

/// A C string pointer, which a `static` may hold once it is `Sync`.
#[repr(transparent)]
pub struct SdkPath(*const u8);

// SAFETY: it points at a constant, never written.
unsafe impl Sync for SdkPath {}

/// Where the runtime is, relative to the executable's folder.
#[unsafe(no_mangle)]
#[used]
pub static D3D12SDKPath: SdkPath = SdkPath(c".\\D3D12\\".as_ptr().cast());
