# Dawn for Windows

`Celestia.Dawn` packages [Dawn](https://dawn.googlesource.com/dawn/) for
Windows x64 and ARM64 with D3D12 as the only backend. It uses the system
FXC shader compiler, not DXC. `build.cmd` pins the same Dawn revision as
[dawn-apple](https://github.com/celestiamobile/dawn-apple).

`dawn.d3dmetal.patch` treats the unknown driver version (`-1`) reported by
CrossOver's D3DMetal as `0.0.0.0` instead of aborting during adapter discovery.
`dawn.shared-fence.patch` only exports a DXGI fence when requested and
rejects D3DMetal's non-owning placeholder instead of closing it at shutdown.
For compute shaders on CrossOver, use a native `d3dcompiler_47.dll` with
Shader Model 5.1 support. The built-in compiler may reject generated HLSL.

## Build

Install Visual Studio with Desktop development with C++, the Windows SDK,
CMake, Ninja, Git and Python 3. For ARM64 also install the ARM64 C++ tools.
From an x64 Native Tools or x64-to-ARM64 Cross Tools command prompt, run
`build.cmd x64` or `build.cmd arm64` respectively. With no argument the
script uses the prompt's target architecture.

Each `dawn-<arch>` directory contains the headers, `webgpu_dawn.lib`,
`webgpu_dawn.dll`, symbols and upstream commit. After building both targets,
run `nuget pack Celestia.Dawn.nuspec` to create the native NuGet package.

## Use

Install `Celestia.Dawn` in a native Visual C++ project. The MSBuild targets
add the include path, define `WGPU_SHARED_LIBRARY`, link `webgpu_dawn.lib`
and copy the DLL to the output directory. Include `<webgpu/webgpu.h>` for C
or `<webgpu/webgpu_cpp.h>` for C++.

Pushes to `main` build both architectures and a `0.0.0-runN` package.
To create a GitHub release, run **Dawn Build** manually with a base version
such as `1.8.0`. The workflow appends the run number and attaches the NuGet
package. PDBs are available separately in the architecture artifacts.
