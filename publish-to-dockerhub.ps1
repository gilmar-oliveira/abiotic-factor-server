# Script para Publicar no Docker Hub
# Uso: .\publish-to-dockerhub.ps1 -Username "SEU_USERNAME" [-Version "v1.0"]

param(
    [Parameter(Mandatory=$true)]
    [string]$Username,
    
    [Parameter(Mandatory=$false)]
    [string]$Version = "latest",
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipBuild = $false
)

$ErrorActionPreference = "Stop"

Write-Host "=== Publicando Imagem no Docker Hub ===" -ForegroundColor Cyan
Write-Host "Username: $Username" -ForegroundColor Yellow
Write-Host "Version: $Version" -ForegroundColor Yellow
Write-Host ""

# Verificar se Docker está rodando
Write-Host "Verificando Docker..." -ForegroundColor Yellow
try {
    docker version | Out-Null
    Write-Host "✓ Docker OK!" -ForegroundColor Green
} catch {
    Write-Host "✗ ERRO: Docker não está rodando!" -ForegroundColor Red
    exit 1
}

# Construir a imagem (se não pular)
if (-not $SkipBuild) {
    Write-Host "Construindo a imagem..." -ForegroundColor Yellow
    try {
        docker build -t abiotic-factor-server .
        Write-Host "✓ Imagem construída!" -ForegroundColor Green
    } catch {
        Write-Host "✗ ERRO: Falha ao construir imagem!" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "⚠ Pulando construção da imagem..." -ForegroundColor Yellow
}

# Verificar se está logado no Docker Hub
Write-Host "Verificando login no Docker Hub..." -ForegroundColor Yellow
try {
    $loginInfo = docker info 2>&1 | Select-String "Username"
    if ($loginInfo) {
        Write-Host "✓ Já logado no Docker Hub!" -ForegroundColor Green
    } else {
        Write-Host "⚠ Fazendo login no Docker Hub..." -ForegroundColor Yellow
        Write-Host "Por favor, digite suas credenciais:" -ForegroundColor Cyan
        docker login
        if ($LASTEXITCODE -ne 0) {
            Write-Host "✗ ERRO: Falha no login!" -ForegroundColor Red
            exit 1
        }
        Write-Host "✓ Login realizado!" -ForegroundColor Green
    }
} catch {
    Write-Host "⚠ Fazendo login no Docker Hub..." -ForegroundColor Yellow
    docker login
}

# Tagear a imagem
$imageName = "$Username/abiotic-factor-server"
Write-Host "Tageando imagem como: $imageName`:$Version" -ForegroundColor Yellow

try {
    docker tag abiotic-factor-server "$imageName`:$Version"
    Write-Host "✓ Imagem tageada!" -ForegroundColor Green
    
    # Se a versão não for 'latest', também tagear como 'latest'
    if ($Version -ne "latest") {
        docker tag abiotic-factor-server "$imageName`:latest"
        Write-Host "✓ Também tageada como 'latest'!" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ ERRO: Falha ao tagear imagem!" -ForegroundColor Red
    exit 1
}

# Publicar no Docker Hub
Write-Host "Publicando no Docker Hub..." -ForegroundColor Yellow
try {
    docker push "$imageName`:$Version"
    Write-Host "✓ Versão $Version publicada!" -ForegroundColor Green
    
    if ($Version -ne "latest") {
        docker push "$imageName`:latest"
        Write-Host "✓ Versão 'latest' publicada!" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ ERRO: Falha ao publicar!" -ForegroundColor Red
    exit 1
}

# Atualizar docker-compose.yml
Write-Host "Atualizando docker-compose.yml..." -ForegroundColor Yellow
try {
    $composeContent = Get-Content "docker-compose.yml" -Raw
    $newContent = $composeContent -replace 'image: "abiotic-factor-server:latest"', "image: `"$imageName`:latest`""
    Set-Content "docker-compose.yml" -Value $newContent
    Write-Host "✓ docker-compose.yml atualizado!" -ForegroundColor Green
} catch {
    Write-Host "⚠ Não foi possível atualizar docker-compose.yml automaticamente" -ForegroundColor Yellow
    Write-Host "   Atualize manualmente para: image: `"$imageName`:latest`"" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "=== Publicação Concluída! ===" -ForegroundColor Green
Write-Host ""
Write-Host "Sua imagem está disponível em:" -ForegroundColor Cyan
Write-Host "  https://hub.docker.com/r/$Username/abiotic-factor-server" -ForegroundColor White
Write-Host ""
Write-Host "Para usar a imagem publicada:" -ForegroundColor Cyan
Write-Host "  docker pull $imageName`:latest" -ForegroundColor White
Write-Host ""
Write-Host "Ou atualize seu docker-compose.yml:" -ForegroundColor Cyan
Write-Host "  image: `"$imageName`:latest`"" -ForegroundColor White