#!/bin/bash

echo "🚀 Iniciando Corretor de Frases com Ollama"
echo "=========================================="

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    echo "❌ Docker não encontrado. Por favor, instale o Docker primeiro."
    echo "   Ubuntu/Debian: sudo apt-get install docker.io docker-compose-plugin"
    exit 1
fi

# Verificar se Docker Compose está disponível
if ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose não encontrado. Por favor, instale o Docker Compose primeiro."
    echo "   Ubuntu/Debian: sudo apt-get install docker-compose-plugin"
    exit 1
fi

echo "✅ Docker encontrado"
echo "✅ Docker Compose encontrado"
echo ""

echo "ℹ️  Se você encontrar erros de permissão, execute:"
echo "   sudo usermod -aG docker $USER"
echo "   newgrp docker"
echo "   Ou execute o projeto com sudo"
echo ""

# Parar containers existentes se estiverem rodando
echo "🛑 Parando containers existentes..."
docker compose down 2>/dev/null || echo "   Nenhum container rodando"

echo "🐳 Iniciando serviços..."
if docker compose up -d; then
    echo "✅ Containers iniciados com sucesso!"
else
    echo "❌ Erro ao iniciar containers. Tentando com sudo..."
    if sudo docker compose up -d; then
        echo "✅ Containers iniciados com sudo!"
    else
        echo "❌ Erro ao iniciar containers mesmo com sudo."
        echo "   Verifique se o Docker está funcionando: docker version"
        exit 1
    fi
fi

echo ""
echo "⏳ Aguardando serviços ficarem prontos..."
echo "   Isso pode levar alguns minutos para baixar o modelo LLaMA 3.2"
echo ""

# Aguardar Ollama ficar disponível
echo "🔄 Verificando Ollama..."
for i in {1..60}; do
    if curl -f http://localhost:11434/api/tags >/dev/null 2>&1; then
        echo "✅ Ollama está online!"
        break
    fi
    echo "   Tentativa $i/60 - aguardando... ($(($i * 10))s)"
    sleep 10
done

# Aguardar aplicação ficar disponível
echo "🔄 Verificando aplicação web..."
for i in {1..60}; do
    if curl -f http://localhost:8080/api/health >/dev/null 2>&1; then
        echo "✅ Aplicação web está online!"
        break
    fi
    echo "   Tentativa $i/60 - aguardando... ($(($i * 10))s)"
    sleep 10
done

echo ""
echo "🎉 Sistema iniciado com sucesso!"
echo ""
echo "📱 Acesse a aplicação em:"
echo "   🌐 http://localhost:8080"
echo ""
echo "📋 Comandos úteis:"
echo "   docker compose logs -f          # Ver logs em tempo real"
echo "   docker compose ps              # Ver status dos containers" 
echo "   docker compose down            # Parar todos os serviços"
echo "   docker compose restart         # Reiniciar serviços"
echo ""
echo "🔍 Status atual do sistema:"
curl -s http://localhost:8080/api/health 2>/dev/null | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(f'   Ollama: {data.get(\"ollama_status\", \"unknown\")}')
    print(f'   Modelo: {\"disponível\" if data.get(\"model_available\") else \"carregando...\"}')
    if data.get('models'):
        print(f'   Modelos: {', '.join(data[\"models\"])}')
except:
    print('   Status: verificando...')
" || echo "   Status: ainda inicializando..."

echo ""
echo "💡 Dicas:"
echo "   • O primeiro uso pode demorar para baixar o modelo (~3GB)"
echo "   • Use Ctrl+C para parar os logs se estiver acompanhando"
echo "   • Para problemas, verifique: docker compose logs"