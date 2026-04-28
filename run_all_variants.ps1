$PYTHON  = "C:\Users\E-190 AI\.conda\envs\dash_env\python.exe"
$BASE    = "C:\Opt\Niharika\CV\DASH"
$DATA    = "C:\Opt\Niharika\CV\FastGS\datasets"
$OUTROOT = "D:\Niharika\cv\dash_output"   # large model files go to D:
$MSVC    = "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Tools\MSVC\14.50.35717\bin\Hostx64\x64"

$env:CUDA_HOME            = "C:\fastgs_env"
$env:PATH                 = "C:\fastgs_env\bin;$($env:USERPROFILE)\.conda\envs\dash_env\Scripts;$MSVC;" + $env:PATH
$env:DISTUTILS_USE_SDK    = "1"
$env:CUDA_VISIBLE_DEVICES = "0"

Set-Location $BASE

New-Item -ItemType Directory -Path $OUTROOT -Force | Out-Null

function Run-Variant {
    param($Tag, $SceneKey, $DataPath, $Images)
    $outDir = "$OUTROOT\${Tag}_${SceneKey}"
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "TRAINING: $Tag / $SceneKey  $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan

    $trainScript = if ($Tag -match "dash") { "train_dash.py" } else { "train.py" }

    $argList = @("-s", $DataPath, "-m", $outDir, "--eval", "--test_iterations", "30000")
    if ($Images) { $argList += @("-i", $Images) }
    if ($Tag -match "fast") { $argList += @("--optimizer_type", "sparse_adam") }
    if ($Tag -match "dash") { $argList += @("--densify_mode", "freq", "--resolution_mode", "freq", "--densify_until_iter", "27000") }

    & $PYTHON $trainScript @argList
}

function Render-And-Metrics {
    param($Tag, $SceneKey)
    $outDir = "$OUTROOT\${Tag}_${SceneKey}"
    Write-Host "Rendering $Tag / $SceneKey ..."
    & $PYTHON render.py -m $outDir --skip_train
    Write-Host "Metrics $Tag / $SceneKey ..."
    & $PYTHON metrics.py -m $outDir
}

# ------------------------------------------------------------------
# All 13 benchmark scenes
# ------------------------------------------------------------------
$allScenes = @(
    # MipNeRF-360 outdoor (downsampled 4x)
    @{ key="bicycle";  path="$DATA\mipnerf360\bicycle";  images="images_4" }
    @{ key="flowers";  path="$DATA\mipnerf360\flowers";  images="images_4" }
    @{ key="garden";   path="$DATA\mipnerf360\garden";   images="images_4" }
    @{ key="stump";    path="$DATA\mipnerf360\stump";    images="images_4" }
    @{ key="treehill"; path="$DATA\mipnerf360\treehill"; images="images_4" }
    # MipNeRF-360 indoor (downsampled 2x)
    @{ key="room";     path="$DATA\mipnerf360\room";     images="images_2" }
    @{ key="counter";  path="$DATA\mipnerf360\counter";  images="images_2" }
    @{ key="kitchen";  path="$DATA\mipnerf360\kitchen";  images="images_2" }
    @{ key="bonsai";   path="$DATA\mipnerf360\bonsai";   images="images_2" }
    # Tanks & Temples
    @{ key="truck"; path="$DATA\tanksandtemples\truck"; images="" }
    @{ key="train"; path="$DATA\tanksandtemples\train"; images="" }
    # Deep Blending
    @{ key="drjohnson"; path="$DATA\db\drjohnson"; images="" }
    @{ key="playroom";  path="$DATA\db\playroom";  images="" }
)

$variants = @("3dgs", "3dgs_fast_dash")

# ------------------------------------------------------------------
# TRAINING — 4 variants × 13 scenes = 52 runs
# ------------------------------------------------------------------
Write-Host "" -ForegroundColor Magenta
Write-Host "  STARTING 26 TRAINING RUNS (3dgs + 3dgs_fast_dash x 13 scenes)  $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Magenta
Write-Host "  Outputs: $OUTROOT" -ForegroundColor Magenta
Write-Host ""

foreach ($variant in $variants) {
    foreach ($scene in $allScenes) {
        Run-Variant -Tag $variant -SceneKey $scene.key -DataPath $scene.path -Images $scene.images
    }
}

# ------------------------------------------------------------------
# RENDERING & METRICS
# ------------------------------------------------------------------
Write-Host "" -ForegroundColor Green
Write-Host "  RENDERING & METRICS  $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Green
Write-Host ""

foreach ($variant in $variants) {
    foreach ($scene in $allScenes) {
        Render-And-Metrics -Tag $variant -SceneKey $scene.key
    }
}

Write-Host "" -ForegroundColor Green
Write-Host "  ALL DONE  $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Green
Write-Host ""
