@echo off
echo ====================================
echo   Servidor Abiotic Factor - Docker
echo ====================================
echo.

echo Verificando se o Docker está rodando...
docker version >nul 2>&1
if errorlevel 1 (
    echo ERRO: Docker não está rodando ou não está instalado!
    echo Por favor, inicie o Docker Desktop ou instale o Docker.
    pause
    exit /b 1
)

echo Docker OK!
echo.

echo Construindo a imagem do servidor...
docker build -t abiotic-factor-server .
if errorlevel 1 (
    echo ERRO: Falha ao construir a imagem Docker!
    pause
    exit /b 1
)

echo.
echo Iniciando o servidor...
docker-compose up -d
if errorlevel 1 (
    echo ERRO: Falha ao iniciar o servidor!
    pause
    exit /b 1
)

echo.
echo ====================================
echo   Servidor iniciado com sucesso!
echo ====================================
echo.
echo O servidor está rodando em background.
echo.
echo Comandos úteis:
echo   - Ver logs: docker-compose logs -f
echo   - Parar servidor: docker-compose down
echo   - Status: docker-compose ps
echo.
echo Pressione qualquer tecla para ver os logs...
pause >nul

docker-compose logs -f