from flask import Flask, request, jsonify
from openai import AzureOpenAI
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

app = Flask(__name__)

# Azure OpenAI Configuration
client = AzureOpenAI(
    api_key=os.getenv("AZURE_OPENAI_API_KEY"),
    api_version=os.getenv("AZURE_OPENAI_API_VERSION", "2024-02-15-preview"),
    azure_endpoint=os.getenv("AZURE_OPENAI_ENDPOINT")
)

DEPLOYMENT_NAME = os.getenv("AZURE_OPENAI_DEPLOYMENT_NAME")

@app.route('/info', methods=['GET'])
def info():
    """
    Returns information about the plugin functionality
    """
    return jsonify({
        "plugin_name": "Text Summarizer Plugin",
        "description": "Summarizes the text received through the prompt using Azure OpenAI",
        "version": "1.0",
        "endpoints": {
            "GET /info": "Returns plugin information",
            "POST /prompt": "Accepts text and returns a summary"
        },
        "model": DEPLOYMENT_NAME or "gpt-4"
    }), 200

@app.route('/prompt', methods=['POST'])
def prompt():
    """
    Accepts a prompt and returns the summarized text using Azure OpenAI
    """
    try:
        # Get request data
        data = request.get_json()
        
        # Validate input
        if not data:
            return jsonify({
                "error": "Invalid request",
                "message": "Request body must be valid JSON"
            }), 400
        
        user_prompt = data.get('prompt', '').strip()
        
        if not user_prompt:
            return jsonify({
                "error": "Empty prompt",
                "message": "The 'prompt' field is required and cannot be empty"
            }), 400
        
        # Prepare the system message for summarization
        system_message = """You are a professional text summarizer. 
Your task is to create concise, accurate summaries of the provided text. 
Keep the summary clear and to the point, capturing the main ideas."""
        
        # Call Azure OpenAI
        try:
            response = client.chat.completions.create(
                model=DEPLOYMENT_NAME,
                messages=[
                    {"role": "system", "content": system_message},
                    {"role": "user", "content": f"Please summarize the following text:\n\n{user_prompt}"}
                ],
                max_tokens=500,
                temperature=0.5
            )
            
            # Extract the summary
            summary = response.choices[0].message.content
            
            return jsonify({
                "success": True,
                "original_length": len(user_prompt),
                "summary": summary,
                "model": DEPLOYMENT_NAME
            }), 200
            
        except Exception as openai_error:
            # Azure OpenAI specific errors
            return jsonify({
                "error": "Azure OpenAI request failed",
                "message": str(openai_error)
            }), 503
            
    except Exception as e:
        # General internal server error
        return jsonify({
            "error": "Internal server error",
            "message": str(e)
        }), 500

@app.route('/health', methods=['GET'])
def health():
    """
    Health check endpoint
    """
    return jsonify({"status": "healthy"}), 200

if __name__ == '__main__':
    # Validate required environment variables
    required_vars = ['AZURE_OPENAI_API_KEY', 'AZURE_OPENAI_ENDPOINT', 'AZURE_OPENAI_DEPLOYMENT_NAME']
    missing_vars = [var for var in required_vars if not os.getenv(var)]
    
    if missing_vars:
        print(f"ERROR: Missing required environment variables: {', '.join(missing_vars)}")
        exit(1)
    
    port = int(os.getenv('PORT', 8000))
    app.run(host='0.0.0.0', port=port, debug=False)
