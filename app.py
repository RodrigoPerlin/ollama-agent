from flask import Flask, render_template, request, jsonify
import requests
import json
import os

app = Flask(__name__)

# Configuração do Ollama
OLLAMA_URL = os.environ.get('OLLAMA_URL', 'http://localhost:11434')
MODEL_NAME = 'llama3.2:3b'

class SentenceCorrector:
    def __init__(self):
        self.ollama_url = OLLAMA_URL
        self.model_name = MODEL_NAME

    def correct_sentence(self, sentence):
        """Corrige uma frase usando o modelo Ollama"""
        try:
            prompt = f"""Você é um corretor de texto especializado em português brasileiro. 
Sua tarefa é corrigir erros de gramática, ortografia e melhorar a clareza do texto.

REGRAS:
1. Mantenha o mesmo sentido e intenção da frase original
2. Corrija apenas erros gramaticais e ortográficos
3. Melhore a clareza se necessário, mas sem alterar o significado
4. Responda APENAS com a frase corrigida, sem explicações adicionais

Frase para corrigir: "{sentence}"

Frase corrigida:"""

            payload = {
                "model": self.model_name,
                "prompt": prompt,
                "stream": False,
                "options": {
                    "temperature": 0.1,
                    "max_tokens": 200
                }
            }

            response = requests.post(
                f"{self.ollama_url}/api/generate",
                json=payload,
                headers={"Content-Type": "application/json"},
                timeout=30
            )

            if response.status_code == 200:
                result = response.json()
                corrected_text = result.get('response', '').strip()
                
                # Limpar possíveis prefixos da resposta
                if corrected_text.lower().startswith('frase corrigida:'):
                    corrected_text = corrected_text[16:].strip()
                
                return {
                    'success': True,
                    'original': sentence,
                    'corrected': corrected_text,
                    'model': self.model_name
                }
            else:
                return {
                    'success': False,
                    'error': f'Erro na API do Ollama: {response.status_code}',
                    'original': sentence
                }

        except requests.exceptions.RequestException as e:
            return {
                'success': False,
                'error': f'Erro de conexão com Ollama: {str(e)}',
                'original': sentence
            }
        except Exception as e:
            return {
                'success': False,
                'error': f'Erro interno: {str(e)}',
                'original': sentence
            }

    def check_health(self):
        """Verifica se o Ollama está funcionando"""
        try:
            response = requests.get(f"{self.ollama_url}/api/tags", timeout=5)
            if response.status_code == 200:
                models = response.json().get('models', [])
                model_exists = any(model.get('name', '').startswith(self.model_name) 
                                 for model in models)
                return {
                    'ollama_status': 'online',
                    'model_available': model_exists,
                    'models': [model.get('name', '') for model in models]
                }
            else:
                return {'ollama_status': 'error', 'model_available': False}
        except:
            return {'ollama_status': 'offline', 'model_available': False}

# Instância do corretor
corrector = SentenceCorrector()

@app.route('/')
def index():
    """Página principal"""
    return render_template('index.html')

@app.route('/api/correct', methods=['POST'])
def correct():
    """Endpoint para correção de frases"""
    data = request.get_json()
    
    if not data or 'sentence' not in data:
        return jsonify({
            'success': False,
            'error': 'Frase não fornecida'
        }), 400
    
    sentence = data['sentence'].strip()
    
    if not sentence:
        return jsonify({
            'success': False,
            'error': 'Frase vazia'
        }), 400
    
    if len(sentence) > 1000:
        return jsonify({
            'success': False,
            'error': 'Frase muito longa (máximo 1000 caracteres)'
        }), 400
    
    result = corrector.correct_sentence(sentence)
    return jsonify(result)

@app.route('/api/health')
def health():
    """Endpoint para verificar o status do sistema"""
    health_status = corrector.check_health()
    return jsonify(health_status)

@app.errorhandler(404)
def not_found(error):
    return jsonify({'error': 'Endpoint não encontrado'}), 404

@app.errorhandler(500)
def internal_error(error):
    return jsonify({'error': 'Erro interno do servidor'}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080, debug=True)