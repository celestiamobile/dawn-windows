@echo off
setlocal
cd /d "%~dp0" || exit /b 1

set "ARCH=%~1"
if not defined ARCH set "ARCH=%VSCMD_ARG_TGT_ARCH%"
if /i "%ARCH%"=="x64" goto build
if /i "%ARCH%"=="arm64" goto build
echo Usage: build.cmd x64 ^| arm64
exit /b 1

:build
if /i not "%ARCH%"=="%VSCMD_ARG_TGT_ARCH%" (
  echo Run from a Visual Studio developer prompt targeting %ARCH%.
  exit /b 1
)

rem Match the Dawn revision in dawn-apple.
set "REV=0fcc604ef839dc3681bc7e6d49c97856b739d99b"
if not exist dawn\.git (
  git init -q dawn || exit /b 1
  git -C dawn remote add origin https://dawn.googlesource.com/dawn || exit /b 1
)
git -C dawn fetch --depth=1 origin %REV% || exit /b 1
git -C dawn checkout --detach %REV% || exit /b 1
for %%P in (dawn.d3dmetal.patch dawn.shared-fence.patch) do (
  git -C dawn apply --reverse --check ..\%%P 2>nul || (
    git -C dawn apply ..\%%P || exit /b 1
  )
)

cmake -S dawn -B out\%ARCH% -G Ninja ^
  -DCMAKE_BUILD_TYPE=RelWithDebInfo ^
  -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded ^
  -DABSL_MSVC_STATIC_RUNTIME=ON ^
  -DDAWN_FETCH_DEPENDENCIES=ON ^
  -DDAWN_BUILD_MONOLITHIC_LIBRARY=SHARED ^
  -DDAWN_ENABLE_INSTALL=ON ^
  -DDAWN_ENABLE_D3D12=ON ^
  -DDAWN_ENABLE_D3D11=OFF ^
  -DDAWN_ENABLE_VULKAN=OFF ^
  -DDAWN_ENABLE_DESKTOP_GL=OFF ^
  -DDAWN_ENABLE_OPENGLES=OFF ^
  -DDAWN_ENABLE_METAL=OFF ^
  -DDAWN_ENABLE_NULL=OFF ^
  -DDAWN_ENABLE_WEBGPU_ON_WEBGPU=OFF ^
  -DDAWN_FORCE_SYSTEM_COMPONENT_LOAD=ON ^
  -DDAWN_USE_GLFW=OFF ^
  -DDAWN_BUILD_SAMPLES=OFF ^
  -DDAWN_BUILD_TESTS=OFF ^
  -DDAWN_BUILD_PROTOBUF=OFF ^
  -DTINT_BUILD_TESTS=OFF ^
  -DTINT_BUILD_CMD_TOOLS=OFF || exit /b 1

cmake --build out\%ARCH% --target webgpu_dawn webgpu_upstream_cpp_headers_gen || exit /b 1
cmake --install out\%ARCH% --prefix dawn-%ARCH% || exit /b 1
copy /y dawn\LICENSE dawn-%ARCH%\LICENSE.txt >nul || exit /b 1
git -C dawn rev-parse HEAD > dawn-%ARCH%\commit.txt || exit /b 1
for %%F in (bin\webgpu_dawn.dll bin\webgpu_dawn.pdb lib\webgpu_dawn.lib include\webgpu\webgpu.h include\webgpu\webgpu_cpp.h) do (
  if not exist dawn-%ARCH%\%%F (
    echo Missing dawn-%ARCH%\%%F
    exit /b 1
  )
)
