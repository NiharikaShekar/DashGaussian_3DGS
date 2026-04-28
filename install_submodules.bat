@echo off
call "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat"

set ENVROOT=C:\Users\E-190 AI\.conda\envs\dash_env
set PYTHON=%ENVROOT%\python.exe
set BASE=C:\Opt\Niharika\CV\DASH

rem Use fastgs_env nvcc (no spaces in path) to avoid ninja quoting issue
rem fastgs_env has same CUDA 12.4
set CUDA_HOME=C:\fastgs_env
set PATH=C:\fastgs_env\bin;%ENVROOT%\Scripts;%ENVROOT%\Library\bin;%PATH%
set DISTUTILS_USE_SDK=1

echo ========================================
echo Installing DashGaussian submodules
echo ========================================
echo CUDA_HOME: %CUDA_HOME%
where nvcc

echo.
echo --- simple-knn ---
"%PYTHON%" -m pip install "%BASE%\submodules\simple-knn" --no-build-isolation
if errorlevel 1 ( echo FAILED: simple-knn & exit /b 1 )

echo.
echo --- fused-ssim ---
"%PYTHON%" -m pip install "%BASE%\submodules\fused-ssim" --no-build-isolation
if errorlevel 1 ( echo FAILED: fused-ssim & exit /b 1 )

echo.
echo --- lanczos-resampling ---
"%PYTHON%" -m pip install "%BASE%\submodules\lanczos-resampling" --no-build-isolation
if errorlevel 1 ( echo FAILED: lanczos-resampling & exit /b 1 )

echo.
echo --- diff-gaussian-rasterization ---
"%PYTHON%" -m pip install "%BASE%\submodules\diff-gaussian-rasterization" --no-build-isolation
if errorlevel 1 ( echo FAILED: diff-gaussian-rasterization & exit /b 1 )

echo.
echo ========================================
echo Verifying imports...
echo ========================================
"%PYTHON%" -c "import simple_knn; print('simple_knn          OK')"
"%PYTHON%" -c "import fused_ssim; print('fused_ssim          OK')"
"%PYTHON%" -c "import FastLanczos; print('FastLanczos         OK')"
"%PYTHON%" -c "from diff_gaussian_rasterization import GaussianRasterizer; print('diff_gaussian_rast  OK')"

echo.
echo All submodules installed successfully!
