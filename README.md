# Corretor de Frases com Ollama

Um sistema completo para correção de frases usando Ollama e o modelo LLaMA 3.2, rodando em containers Docker com interface web moderna.

## 🚀 Funcionalidades

- **Interface Web Moderna**: Interface responsiva e intuitiva para correção de frases
- **Correção Inteligente**: Usa o modelo LLaMA 3.2 via Ollama para corrigir gramática, ortografia e clareza
- **Containerizado**: Roda completamente em Docker para fácil implantação
- **Monitoramento**: Status em tempo real do sistema e modelo
- **Português Brasileiro**: Otimizado para correções em português brasileiro

## 🏗️ Arquitetura

```
├── Frontend (HTML/CSS/JS) - Interface de usuário
├── Backend (Python/Flask) - API REST
├── Ollama Server - Servidor de LLM
└── Docker Compose - Orquestração dos serviços
```

## 📋 Pré-requisitos

- Docker (versão 20.10+)
- Docker Compose (versão 1.28+)
- Pelo menos 4GB de RAM disponível
- 3GB de espaço em disco para o modelo

## 🔧 Instalação e Execução

### 1. Clone ou baixe o projeto
```bash
git clone <seu-repositório>
cd OLLMA
```

### 2. Inicie os serviços
```bash
docker compose up -d
```

### 3. Aguarde a instalação do modelo
O sistema irá automaticamente:
- Baixar a imagem do Ollama
- Instalar o modelo LLaMA 3.2 (3B parâmetros)
- Iniciar a aplicação web

Este processo pode levar 5-15 minutos dependendo da sua conexão.

### 4. Acesse a aplicação
Abra seu navegador em: `http://localhost:8080`

## 📡 API Endpoints

### `POST /api/correct`
Corrige uma frase fornecida.

**Request:**
```json
{
    "sentence": "Eu foi na loja ontem e comprei alguns coisa."
}
```

**Response:**
```json
{
    "success": true,
    "original": "Eu foi na loja ontem e comprei alguns coisa.",
    "corrected": "Eu fui à loja ontem e comprei algumas coisas.",
    "model": "llama3.2:3b"
}
```

### `GET /api/health`
Verifica o status do sistema.

**Response:**
```json
{
    "ollama_status": "online",
    "model_available": true,
    "models": ["llama3.2:3b"]
}
```

## 🐳 Comandos Docker Úteis

### Ver logs dos serviços
```bash
# Todos os serviços
docker compose logs -f

# Apenas o Ollama
docker compose logs -f ollama

# Apenas a aplicação
docker compose logs -f sentence-corrector
```

### Parar os serviços
```bash
docker compose down
```

### Parar e remover volumes (reset completo)
```bash
docker compose down -v
```

### Verificar status dos containers
```bash
docker compose ps
```

## ⚙️ Configuração

### Variáveis de Ambiente

#### No docker-compose.yml:
- `OLLAMA_HOST=0.0.0.0` - Host do Ollama
- `OLLAMA_URL=http://ollama:11434` - URL do Ollama para a aplicação

### Customização do Modelo

Para usar um modelo diferente, edite o arquivo `start.sh` e `app.py`:

1. **start.sh** - Linha do curl para download:
```bash
curl -X POST http://ollama:11434/api/pull -d '{"name":"seu-modelo"}'
```

2. **app.py** - Variável MODEL_NAME:
```python
MODEL_NAME = 'seu-modelo'
```

### Modelos Recomendados

- `llama3.2:3b` (padrão) - Rápido, 3GB
- `llama3.2:1b` - Muito rápido, 1GB  
- `llama3.1:8b` - Melhor qualidade, 8GB
- `gemma2:2b` - Alternativa rápida, 2GB

## 🔍 Monitoramento e Troubleshooting

### 1. Verificar se o Ollama está rodando
```bash
curl http://localhost:11434/api/tags
```

### 2. Testar correção via API
```bash
curl -X POST http://localhost:8080/api/correct \
  -H "Content-Type: application/json" \
  -d '{"sentence":"teste de frase"}'
```

### 3. Verificar saúde do sistema
```bash
curl http://localhost:8080/api/health
```

### 4. Problemas comuns

**Erro "Ollama não disponível":**
- Aguarde alguns minutos para o download do modelo
- Verifique logs: `docker-compose logs ollama`

**Aplicação não carrega:**
- Verifique se as portas 8080 e 11434 estão livres
- Reinicie: `docker compose restart`

**Modelo não encontrado:**
- Verifique se o download terminou: `docker compose logs sentence-corrector`
- Reinstale o modelo: `docker compose down -v && docker compose up -d`

## 📊 Uso de Recursos

- **RAM**: 2-4GB (dependendo do modelo)
- **CPU**: Moderado durante inferência
- **Disco**: ~3GB para modelo LLaMA 3.2:3b
- **Rede**: ~1-2GB para download inicial do modelo

## 🔒 Segurança

- Por padrão, a aplicação roda apenas localmente
- Para produção, configure HTTPS e autenticação
- Limite o tamanho das requisições (já configurado: 1000 chars)

## 🧪 Desenvolvimento

### Executar em modo desenvolvimento
```bash
# Apenas o Ollama
docker compose up -d ollama

# Aplicação local
pip install -r requirements.txt
OLLAMA_URL=http://localhost:11434 python app.py
```

### Estrutura do projeto
```
├── app.py                 # Aplicação Flask principal
├── requirements.txt       # Dependências Python
├── Dockerfile            # Imagem da aplicação
├── docker-compose.yml    # Orquestração dos serviços
├── start.sh              # Script de inicialização
├── templates/
│   └── index.html        # Interface web
└── README.md             # Este arquivo
```

## 📝 Contribuição

1. Faça um fork do projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo LICENSE para mais detalhes.

## 🤝 Suporte

- Abra uma issue no GitHub para bugs
- Para dúvidas, consulte a documentação do Ollama
- Para melhorias, envie uma Pull Request

---

Desenvolvido com ❤️ usando Ollama, LLaMA 3.2, Flask e Docker.