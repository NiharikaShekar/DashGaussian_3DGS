$PYTHON = "C:\Users\E-190 AI\.conda\envs\dash_env\python.exe"
$BASE   = "C:\Opt\Niharika\CV\DASH"
$MSVC   = "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Tools\MSVC\14.50.35717\bin\Hostx64\x64"
$CUDA   = "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.4\bin"

$env:PATH           = "$MSVC;$CUDA;" + $env:PATH
$env:DISTUTILS_USE_SDK = "1"
$env:CUDA_HOME      = "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.4"

Set-Location $BASE

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Installing DashGaussian submodules"      -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

function Install-Sub {
    param($Name, $SubPath)
    Write-Host "`n--- $Name ---" -ForegroundColor Yellow
    & $PYTHON -m pip install -e "$BASE\$SubPath" --no-build-isolation
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $Name" -ForegroundColor Red
        exit 1
    }
}

Install-Sub "simple-knn"                  "submodules\simple-knn"
Install-Sub "fused-ssim"                  "submodules\fused-ssim"
Install-Sub "lanczos-resampling"          "submodules\lanczos-resampling"
Install-Sub "diff-gaussian-rasterization" "submodules\diff-gaussian-rasterization"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Verifying imports..."                      -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

& $PYTHON -c "import simple_knn; print('simple_knn          OK')"
& $PYTHON -c "import fused_ssim; print('fused_ssim          OK')"
& $PYTHON -c "import FastLanczos; print('FastLanczos         OK')"
& $PYTHON -c "from diff_gaussian_rasterization import GaussianRasterizer; print('diff_gaussian_rast  OK')"

Write-Host "`nAll submodules installed successfully!" -ForegroundColor Green
