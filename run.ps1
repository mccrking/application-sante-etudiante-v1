# Script de lancement de l'application Santé Étudiant
# Usage: .\run.ps1

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "   Application Santé Étudiant   " -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Configuration du PATH pour Flutter
$flutterPath = "C:\Users\User\flutter\bin"
$powershellPath = "C:\Windows\System32\WindowsPowerShell\v1.0"
$env:Path = "$flutterPath;$powershellPath;" + $env:Path

Write-Host "✓ Configuration du PATH Flutter" -ForegroundColor Green

# Vérification de Flutter
Write-Host "Vérification de Flutter..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>&1 | Select-Object -First 1
    Write-Host "✓ $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Flutter non trouvé!" -ForegroundColor Red
    Write-Host "Assurez-vous que Flutter est installé dans C:\Users\User\flutter" -ForegroundColor Yellow
    exit 1
}

# Installation des dépendances
Write-Host ""
Write-Host "Installation des dépendances..." -ForegroundColor Yellow
flutter pub get

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Erreur lors de l'installation des dépendances" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Dépendances installées" -ForegroundColor Green

# Vérification de la configuration Firebase
Write-Host ""
$firebaseConfigured = Test-Path "lib\firebase_options.dart"
if ($firebaseConfigured) {
    $content = Get-Content "lib\firebase_options.dart" -Raw
    if ($content -match "VOTRE_API_KEY") {
        Write-Host "⚠ ATTENTION: Firebase n'est pas configuré!" -ForegroundColor Yellow
        Write-Host "  Lisez le fichier FIREBASE_SETUP.md pour configurer Firebase" -ForegroundColor Yellow
        Write-Host ""
        $continue = Read-Host "Voulez-vous continuer quand même? (o/n)"
        if ($continue -ne "o") {
            exit 0
        }
    } else {
        Write-Host "✓ Configuration Firebase détectée" -ForegroundColor Green
    }
}

# Menu de sélection
Write-Host ""
Write-Host "Sélectionnez la plateforme:" -ForegroundColor Cyan
Write-Host "1. Chrome (Web) - Recommandé" -ForegroundColor White
Write-Host "2. Windows Desktop" -ForegroundColor White
Write-Host "3. Quitter" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Votre choix (1-3)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Lancement sur Chrome..." -ForegroundColor Green
        Write-Host "L'application va s'ouvrir dans votre navigateur" -ForegroundColor Yellow
        Write-Host ""
        flutter run -d chrome
    }
    "2" {
        Write-Host ""
        Write-Host "Lancement sur Windows..." -ForegroundColor Green
        flutter run -d windows
    }
    "3" {
        Write-Host "Au revoir!" -ForegroundColor Cyan
        exit 0
    }
    default {
        Write-Host "Choix invalide!" -ForegroundColor Red
        exit 1
    }
}
