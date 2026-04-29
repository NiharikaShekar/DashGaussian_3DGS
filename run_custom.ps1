$PYTHON  = "C:\Users\E-190 AI\.conda\envs\dash_env\python.exe"
$BASE    = "C:\Opt\Niharika\CV\DASH"
$OUTROOT = "D:\Niharika\cv\dash_output"
$MSVC    = "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Tools\MSVC\14.50.35717\bin\Hostx64\x64"

$env:CUDA_HOME            = "C:\fastgs_env"
$env:PATH                 = "C:\fastgs_env\bin;$($env:USERPROFILE)\.conda\envs\dash_env\Scripts;$MSVC;" + $env:PATH
$env:DISTUTILS_USE_SDK    = "1"
$env:CUDA_VISIBLE_DEVICES = "0"

Set-Location $BASE

function Run-Variant {
    param($Tag, $SceneKey, $DataPath)
    $outDir = "$OUTROOT\${Tag}_${SceneKey}"
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "TRAINING: $Tag / $SceneKey  $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan

    $trainScript = if ($Tag -match "dash") { "train_dash.py" } else { "train.py" }

    $argList = @("-s", $DataPath, "-m", $outDir, "--eval", "--test_iterations", "30000")
    if ($Tag -match "fast") { $argList += @("--optimizer_type", "sparse_adam") }
    if ($Tag -match "dash") { $argList += @("--densify_mode", "freq", "--resolution_mode", "freq", "--densify_until_iter", "27000") }

    & $PYTHON $trainScript @argList
}

# --- bench ---
Run-Variant -Tag "3dgs"           -SceneKey "bench" -DataPath "C:\Opt\Niharika\CV\FastGS\datasets\bench"
Run-Variant -Tag "3dgs_fast_dash" -SceneKey "bench" -DataPath "C:\Opt\Niharika\CV\FastGS\datasets\bench"

# --- car ---
Run-Variant -Tag "3dgs"           -SceneKey "car" -DataPath "D:\Niharika\cv\car"
Run-Variant -Tag "3dgs_fast_dash" -SceneKey "car" -DataPath "D:\Niharika\cv\car"

# --- render & metrics ---
foreach ($tag in @("3dgs", "3dgs_fast_dash")) {
    foreach ($scene in @("bench", "car")) {
        Write-Host "Rendering $tag / $scene ..."
        & $PYTHON render.py -m "$OUTROOT\${tag}_${scene}" --skip_train
        Write-Host "Metrics $tag / $scene ..."
        & $PYTHON metrics.py -m "$OUTROOT\${tag}_${scene}"
    }
}

Write-Host "ALL DONE  $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Green
