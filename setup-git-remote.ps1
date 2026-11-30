# ============================================================
# Script de Configuration Git Remote
# Automatise l'ajout du remote et le push initial
# ============================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Configuration Git Remote" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier si un remote existe déjà
$currentRemote = git remote -v 2>&1
if ($currentRemote -match "origin") {
    Write-Host "[INFO] Un remote 'origin' existe déjà :" -ForegroundColor Yellow
    Write-Host $currentRemote -ForegroundColor Gray
    Write-Host ""
    $overwrite = Read-Host "Voulez-vous le remplacer? (o/n)"
    if ($overwrite -eq "o" -or $overwrite -eq "O") {
        git remote remove origin
        Write-Host "[OK] Remote 'origin' supprimé" -ForegroundColor Green
    } else {
        Write-Host "[ANNULE] Conservation du remote existant" -ForegroundColor Yellow
        exit 0
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Création du Repository GitHub" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Allez sur : https://github.com/new" -ForegroundColor Yellow
Write-Host "2. Créez un nouveau repository avec le nom : classe_nomEtudiant" -ForegroundColor Yellow
Write-Host "   Exemple : 5SIM1-YosrLarbech" -ForegroundColor Gray
Write-Host "3. Choisissez 'Public' ou 'Private'" -ForegroundColor Yellow
Write-Host "4. NE PAS cocher 'Initialize with README'" -ForegroundColor Red
Write-Host "5. Cliquez 'Create repository'" -ForegroundColor Yellow
Write-Host ""

# Demander l'URL du repository
Write-Host "Entrez l'URL de votre repository GitHub :" -ForegroundColor Cyan
Write-Host "Format HTTPS : https://github.com/USERNAME/REPO.git" -ForegroundColor Gray
Write-Host "Format SSH   : git@github.com:USERNAME/REPO.git" -ForegroundColor Gray
Write-Host ""
$repoUrl = Read-Host "URL du repository"

if ([string]::IsNullOrWhiteSpace($repoUrl)) {
    Write-Host "[ERREUR] URL vide. Abandon." -ForegroundColor Red
    exit 1
}

# Validation basique de l'URL
if ($repoUrl -notmatch "github\.com|gitlab\.com|\.git$") {
    Write-Host "[ATTENTION] L'URL ne semble pas être une URL Git valide" -ForegroundColor Yellow
    $continue = Read-Host "Continuer quand meme? (o/n)"
    if ($continue -ne "o" -and $continue -ne "O") {
        Write-Host "[ANNULE]" -ForegroundColor Yellow
        exit 0
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Configuration du Remote" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Ajouter le remote
Write-Host "[1/3] Ajout du remote 'origin'..." -ForegroundColor Yellow
git remote add origin $repoUrl

if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] Remote ajouté avec succès" -ForegroundColor Green
} else {
    Write-Host "  [ERREUR] Échec de l'ajout du remote" -ForegroundColor Red
    exit 1
}

# Vérifier le remote
Write-Host ""
Write-Host "[2/3] Vérification du remote..." -ForegroundColor Yellow
$remoteCheck = git remote -v
Write-Host $remoteCheck -ForegroundColor Gray

# Vérifier la branche
Write-Host ""
Write-Host "[3/3] Vérification de la branche..." -ForegroundColor Yellow
$currentBranch = git branch --show-current
Write-Host "  Branche actuelle : $currentBranch" -ForegroundColor Gray

if ($currentBranch -ne "main") {
    Write-Host "  [INFO] Renommage de la branche en 'main'..." -ForegroundColor Yellow
    git branch -M main
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Push Initial" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$push = Read-Host "Voulez-vous pusher le code maintenant? (o/n)"
if ($push -eq "o" -or $push -eq "O") {
    Write-Host ""
    Write-Host "[PUSH] Envoi du code vers GitHub..." -ForegroundColor Yellow
    Write-Host ""
    
    git push -u origin main
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host " SUCCÈS !" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "Votre code a été poussé avec succès sur :" -ForegroundColor Green
        Write-Host "  $repoUrl" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Prochaine étape : Configurer Jenkins" -ForegroundColor Yellow
        Write-Host "  → Consultez GUIDE_MI_VALIDATION.md" -ForegroundColor Gray
        Write-Host ""
    } else {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Red
        Write-Host " ERREUR" -ForegroundColor Red
        Write-Host "========================================" -ForegroundColor Red
        Write-Host ""
        Write-Host "Le push a échoué. Causes possibles :" -ForegroundColor Yellow
        Write-Host "  1. Authentification requise (GitHub token/password)" -ForegroundColor Gray
        Write-Host "  2. Repository inexistant ou inaccessible" -ForegroundColor Gray
        Write-Host "  3. Pas de droits en écriture" -ForegroundColor Gray
        Write-Host ""
        Write-Host "Solutions :" -ForegroundColor Cyan
        Write-Host "  - Utilisez HTTPS avec un Personal Access Token" -ForegroundColor Gray
        Write-Host "  - Ou utilisez SSH avec une clé SSH configurée" -ForegroundColor Gray
        Write-Host ""
        Write-Host "Réessayez manuellement :" -ForegroundColor Yellow
        Write-Host "  git push -u origin main" -ForegroundColor Gray
        Write-Host ""
    }
} else {
    Write-Host ""
    Write-Host "[INFO] Push annulé" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Pour pusher plus tard, exécutez :" -ForegroundColor Cyan
    Write-Host "  git push -u origin main" -ForegroundColor Gray
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Cyan
