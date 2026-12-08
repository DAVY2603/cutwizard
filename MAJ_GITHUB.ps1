# MAJ_GITHUB.ps1 - met a jour le depot GitHub de CutWizard avec le contenu du dossier "site"
# Utilisation (PowerShell) :
#   powershell -ExecutionPolicy Bypass -File .\MAJ_GITHUB.ps1
#   (autre dossier de depot : -Repo "D:\mon\depot")
param(
  [string]$Repo = "C:\Temp\git hub",
  [string]$Branch = "main"
)

$site = Join-Path $PSScriptRoot "site"
if (-not (Test-Path (Join-Path $site "index.html"))) { Write-Host "Dossier 'site' introuvable a cote du script." -ForegroundColor Red; exit 1 }
if (-not (Test-Path (Join-Path $Repo ".git"))) { Write-Host "Depot Git introuvable dans $Repo" -ForegroundColor Red; exit 1 }

Set-Location $Repo

# 1) supprimer les anciens bundles JavaScript
$js = Join-Path $Repo "appweb\static\js\web"
if (Test-Path $js) { Get-ChildItem $js -Filter "index-*.js" | Remove-Item -Force }

# 2) copier le site complet (le dossier .git n'est pas touche)
robocopy $site $Repo /E /XD .git | Out-Null
if ($LASTEXITCODE -ge 8) { Write-Host "Echec de la copie (robocopy $LASTEXITCODE)" -ForegroundColor Red; exit 1 }

# 3) commit + push
git add -A
git status --short
$msg = Join-Path $env:TEMP "cutwizard_commit.txt"
@"
CutWizard v144.68

- Sciage : Challenger prioritaire pour profiles en acier de construction non allie
- Profiles H/I et U : popup type puis dimension, schema, cotes A B C D, liste compacte
- Sciage : choix "Je cherche / J'ai deja une lame", barre d'etapes, liste des champs manquants
- Jaune Miel (#F5B700) sur les nouveaux elements
- Gamme Challenger : 28 references (dentures XL) + famille Challenger EDGE LOCK (7 references), prioritaire pour profiles et tubes
"@ | Set-Content -Path $msg -Encoding ASCII
git commit -F $msg
git push origin $Branch
Write-Host "Termine. Attendez environ 1 minute puis rechargez cutwizard.com (Ctrl+F5)." -ForegroundColor Green
