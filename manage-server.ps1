# Script de Gerenciamento do Servidor Abiotic Factor
# Uso: .\manage-server.ps1 [build|start|stop|restart|logs|status|update]

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("build", "start", "stop", "restart", "logs", "status", "update", "shell", "publish")]
    [string]$Action
)

$ErrorActionPreference = "Stop"

Write-Host "=== Gerenciador do Servidor Abiotic Factor ===" -ForegroundColor Cyan

switch ($Action) {
    "build" {
        Write-Host "Construindo a imagem Docker..." -ForegroundColor Yellow
        docker build -t abiotic-factor-server .
        Write-Host "Imagem construída com sucesso!" -ForegroundColor Green
    }
    
    "start" {
        Write-Host "Iniciando o servidor..." -ForegroundColor Yellow
        docker-compose up -d
        Write-Host "Servidor iniciado em background!" -ForegroundColor Green
        Write-Host "Use 'logs' para ver os logs do servidor." -ForegroundColor Cyan
    }
    
    "stop" {
        Write-Host "Parando o servidor..." -ForegroundColor Yellow
        docker-compose down
        Write-Host "Servidor parado!" -ForegroundColor Green
    }
    
    "restart" {
        Write-Host "Reiniciando o servidor..." -ForegroundColor Yellow
        docker-compose restart
        Write-Host "Servidor reiniciado!" -ForegroundColor Green
    }
    
    "logs" {
        Write-Host "Exibindo logs do servidor (Ctrl+C para sair)..." -ForegroundColor Yellow
        docker-compose logs -f
    }
    
    "status" {
        Write-Host "Status do servidor:" -ForegroundColor Yellow
        docker-compose ps
        
        Write-Host "`nEstatísticas do container:" -ForegroundColor Yellow
        $containerId = docker-compose ps -q abiotic-server
        if ($containerId) {
            docker stats $containerId --no-stream
        } else {
            Write-Host "Container não está rodando." -ForegroundColor Red
        }
    }
    
    "update" {
        Write-Host "Atualizando servidor..." -ForegroundColor Yellow
        Write-Host "1. Parando servidor..." -ForegroundColor Yellow
        docker-compose down
        
        Write-Host "2. Reconstruindo imagem..." -ForegroundColor Yellow
        docker build -t abiotic-factor-server . --no-cache
        
        Write-Host "3. Iniciando servidor atualizado..." -ForegroundColor Yellow
        docker-compose up -d
        
        Write-Host "Servidor atualizado e reiniciado!" -ForegroundColor Green
    }
    
    "shell" {
        Write-Host "Acessando terminal do container..." -ForegroundColor Yellow
        docker-compose exec abiotic-server bash
    }
    
    "publish" {
        Write-Host "Para publicar no Docker Hub, use o script dedicado:" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Exemplo:" -ForegroundColor Cyan
        Write-Host "  .\publish-to-dockerhub.ps1 -Username `"gilmarfoz`"" -ForegroundColor White
        Write-Host ""
        Write-Host "Ou com versão específica:" -ForegroundColor Cyan
        Write-Host "  .\publish-to-dockerhub.ps1 -Username `"gilmarfoz`" -Version `"v1.0`"" -ForegroundColor White
        Write-Host ""
        Write-Host "Veja mais detalhes em: DOCKER-HUB-GUIDE.md" -ForegroundColor Yellow
    }
}

Write-Host "`n=== Operação concluída ===" -ForegroundColor Cyan