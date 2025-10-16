#!/bin/bash

echo "🚀 Iniciando Corretor de Frases com Ollama"
echo "=========================================="

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    echo "❌ Docker não encontrado. Por favor, instale o Docker primeiro."
    exit 1
fi

# Verificar se Docker Compose está instalado
if ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose não encontrado. Por favor, instale o Docker Compose primeiro."
    exit 1
fi

echo "✅ Docker encontrado"
echo "✅ Docker Compose encontrado"
echo ""

# Parar containers existentes se estiverem rodando
echo "🛑 Parando containers existentes..."
sudo docker compose down 2>/dev/null

echo "🐳 Iniciando serviços..."
sudo docker compose up -d

echo ""
echo "⏳ Aguardando serviços ficarem prontos..."
echo ""

# Aguardar Ollama ficar disponível
echo "🔄 Verificando Ollama..."
for i in {1..30}; do
    if curl -f http://localhost:11434/api/tags >/dev/null 2>&1; then
        echo "✅ Ollama está online!"
        break
    fi
    echo "   Tentativa $i/30 - aguardando..."
    sleep 10
done

# Aguardar aplicação ficar disponível
echo "🔄 Verificando aplicação web..."
for i in {1..30}; do
    if curl -f http://localhost:8080/api/health >/dev/null 2>&1; then
        echo "✅ Aplicação web está online!"
        break
    fi
    echo "   Tentativa $i/30 - aguardando..."
    sleep 10
done

echo ""
echo "🎉 Sistema iniciado com sucesso!"
echo "📱 Acesse: http://localhost:8080"
echo ""
echo "📋 Comandos úteis:"
echo "   docker compose logs -f          # Ver logs"
echo "   docker compose ps              # Ver status"
echo "   docker compose down            # Parar tudo"
echo ""
echo "🔍 Status do sistema:"
curl -s http://localhost:8080/api/health | python3 -m json.tool 2>/dev/null || echo "Status não disponível ainda"