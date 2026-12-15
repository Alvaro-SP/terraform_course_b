param(
    [string[]] $Var = @(),
    [string]   $AprobadoPor = "",
    [string]   $Motivo = "",
    [switch]   $Aplicar
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Write-Paso($texto) { Write-Host ""; Write-Host "==> $texto" -ForegroundColor Cyan }
function Stop-Gate($texto, $codigo) {
    Write-Host ""
    Write-Host "XX  $texto" -ForegroundColor Red
    exit $codigo
}

Write-Paso "1/6  terraform validate"
terraform validate -no-color
if ($LASTEXITCODE -ne 0) { Stop-Gate "La configuración no es válida." 1 }

Write-Paso "2/6  terraform plan -out tfplan"
$argsPlan = @("plan", "-out", "tfplan", "-input=false", "-no-color")
foreach ($v in $Var) { $argsPlan += @("-var", $v) }
& terraform @argsPlan | Select-String -Pattern "Plan:|No changes|Error" | ForEach-Object { $_.Line }
if ($LASTEXITCODE -ne 0) { Stop-Gate "El plan falló." 1 }

Write-Paso "3/6  terraform show -json tfplan > plan.json"
cmd /c "terraform show -json tfplan > plan.json"
if ($LASTEXITCODE -ne 0) { Stop-Gate "No se pudo generar plan.json." 1 }

Write-Paso "4/6  Policies HARD-MANDATORY (sin override)"
conftest test plan.json -p politicas/hard --all-namespaces --no-color
if ($LASTEXITCODE -ne 0) {
    Stop-Gate "BLOQUEADO por una policy hard-mandatory. Corrige el código: nadie puede aprobar esto." 2
}

Write-Paso "5/6  Policies SOFT-MANDATORY (override con aprobación)"
conftest test plan.json -p politicas/soft -p politicas/lib -d datos --all-namespaces --no-color
if ($LASTEXITCODE -ne 0) {
    if ($AprobadoPor -eq "" -or $Motivo -eq "") {
        Stop-Gate ("DETENIDO por una policy soft-mandatory. Corrige el código o pide un override:`n" +
                   "    .\gate.ps1 ... -AprobadoPor ""nombre"" -Motivo ""por qué""") 3
    }
    $registro = [pscustomobject]@{
        Fecha       = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        Usuario     = $env:USERNAME
        AprobadoPor = $AprobadoPor
        Motivo      = $Motivo
        Variables   = ($Var -join "; ")
    }
    $registro | Export-Csv -Path "excepciones.csv" -Append -NoTypeInformation -Encoding UTF8
    Write-Host "!!  OVERRIDE aprobado por $AprobadoPor. Registrado en excepciones.csv" -ForegroundColor Yellow
}

Write-Paso "6/6  Policies ADVISORY (solo informan)"
conftest test plan.json -p politicas/advisory -p politicas/lib -d datos --all-namespaces --no-color

Write-Host ""
Write-Host "OK  El plan pasó el gate." -ForegroundColor Green

if ($Aplicar) {
    Write-Paso "terraform apply tfplan"
    terraform apply -input=false -no-color tfplan
    if ($LASTEXITCODE -ne 0) { Stop-Gate "El apply falló." 1 }
} else {
    Write-Host "    Para aplicar: .\gate.ps1 -Aplicar  (con las mismas -Var)"
}
exit 0
