# Abiotic Factor Server Docker

Servidor dedicado do Abiotic Factor rodando em Docker usando Wine para executar o servidor Windows no Linux.

## Características

- **Auto-atualização**: O servidor pode ser configurado para verificar atualizações automaticamente
- **Integração Discord**: Webhook opcional para enviar códigos de sessão para o Discord
- **Persistência de dados**: Save games e configurações são preservados
- **Configuração flexível**: Muitas opções configuráveis via variáveis de ambiente

## Setup Rápido

1. **Clone ou baixe este repositório**
2. **Edite o arquivo `docker-compose.yml`** e ajuste as variáveis de ambiente conforme necessário:
   - `ServerPassword`: Senha do servidor
   - `SteamServerName`: Nome do servidor
   - Outras opções conforme necessário

3. **Construa e execute o servidor**:
   ```bash
   # Construir a imagem Docker
   docker build -t abiotic-factor-server .
   
   # Iniciar o servidor
   docker-compose up -d
   ```

## Configuração

### Variáveis de Ambiente Disponíveis

| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `MaxServerPlayers` | `6` | Número máximo de jogadores |
| `Port` | `7777` | Porta do servidor de jogo |
| `QueryPort` | `27015` | Porta de consulta do servidor |
| `ServerPassword` | `password` | Senha do servidor |
| `AdminPassword` | `admin` | Senha de administrador |
| `SteamServerName` | `LinuxServer` | Nome do servidor no Steam |
| `UsePerfThreads` | `true` | Usar threads de performance |
| `NoAsyncLoadingThread` | `true` | Desabilitar thread de carregamento assíncrono |
| `WorldSaveName` | `Cascade` | Nome do save world |
| `AutoUpdate` | `true` | Auto-atualizar na inicialização |
| `AdditionalArgs` | | Argumentos adicionais para o servidor |
| `DISCORD_WEBHOOK_URL` | | URL do webhook do Discord (opcional) |

### Integração Discord

Para receber códigos de sessão no Discord:

1. Crie um webhook no seu servidor Discord
2. Descomente e configure a variável `DISCORD_WEBHOOK_URL` no `docker-compose.yml`
3. Reinicie o servidor

## Portas

O servidor usa as seguintes portas (configuráveis):
- **7777/UDP**: Porta principal do jogo
- **27015/UDP**: Porta de consulta Steam

Certifique-se de que essas portas estejam abertas no firewall/roteador para acesso externo.

## Volumes

- `./gamefiles`: Arquivos do servidor e do jogo
- `./data`: Saves e configurações do servidor

## Atualização

### Atualizar o Servidor de Jogo

1. **Automática**: Defina `AutoUpdate=true` (padrão)
2. **Manual**: Delete a pasta `gamefiles` e reinicie o container

### Atualizar o Container

```bash
# Reconstruir a imagem
docker build -t abiotic-factor-server .

# Reiniciar com a nova imagem
docker-compose up -d --force-recreate
```

## Comandos Úteis

```bash
# Ver logs do servidor
docker-compose logs -f

# Parar o servidor
docker-compose down

# Reiniciar o servidor
docker-compose restart

# Acessar o terminal do container
docker-compose exec abiotic-server bash
```

## Solução de Problemas

### Servidor não inicia
- Verifique os logs: `docker-compose logs`
- Certifique-se de que as portas não estão em uso
- Verifique se há espaço em disco suficiente

### Não consigo conectar
- Verifique se as portas estão abertas no firewall
- Confirme se o servidor está rodando: `docker-compose ps`
- Verifique os logs para erros

### Performance
- Ajuste `MaxServerPlayers` conforme a capacidade do servidor
- Configure `UsePerfThreads` e `NoAsyncLoadingThread` conforme necessário

## Estrutura de Arquivos

```
abiotic-factor-server/
├── Dockerfile              # Configuração da imagem Docker
├── entrypoint.sh           # Script de inicialização
├── docker-compose.yml      # Configuração do Docker Compose
├── .dockerignore          # Arquivos ignorados pelo Docker
├── README.md              # Este arquivo
├── gamefiles/             # Arquivos do jogo (criado automaticamente)
└── data/                  # Saves e configurações (criado automaticamente)
```

## Créditos

Baseado no projeto [abiotic-factor-linux-docker](https://github.com/thisismygithubok/abiotic-factor-linux-docker) com melhorias e adaptações.