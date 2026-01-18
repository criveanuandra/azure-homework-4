# Homework 4 - Text Summarizer Plugin

## Plugin Description

This is a **Text Summarizer Plugin** that uses Azure OpenAI to generate concise summaries of input text. The plugin exposes a simple REST API that accepts text and returns an AI-generated summary.

## Public API URL

```
https://YOUR-WEB-APP-NAME.azurewebsites.net
```

*(Replace with your actual deployed URL after deployment)*

## Functionality

The plugin provides two main endpoints:

1. **GET /info** - Returns metadata about the plugin
2. **POST /prompt** - Accepts text and returns a summary
3. **GET /health** - Health check endpoint

## Azure OpenAI Configuration

- **Model**: GPT-4 (or GPT-3.5-Turbo)
- **Deployment Name**: Configured via `AZURE_OPENAI_DEPLOYMENT_NAME` environment variable
- **API Version**: 2024-02-15-preview
- **Authentication**: API Key (stored in Azure App Service Configuration)

## API Endpoints

### 1. GET /info

Returns information about the plugin.

**Request:**
```bash
curl -X GET https://YOUR-WEB-APP-NAME.azurewebsites.net/info
```

**Response:**
```json
{
  "plugin_name": "Text Summarizer Plugin",
  "description": "Summarizes the text received through the prompt using Azure OpenAI",
  "version": "1.0",
  "endpoints": {
    "GET /info": "Returns plugin information",
    "POST /prompt": "Accepts text and returns a summary"
  },
  "model": "gpt-4-deployment"
}
```

**Status Code:** `200 OK`

---

### 2. POST /prompt

Accepts text and returns a summary.

**Request:**
```bash
curl -X POST https://YOUR-WEB-APP-NAME.azurewebsites.net/prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Artificial intelligence (AI) is intelligence demonstrated by machines, in contrast to the natural intelligence displayed by humans and animals. Leading AI textbooks define the field as the study of intelligent agents: any device that perceives its environment and takes actions that maximize its chance of successfully achieving its goals. Colloquially, the term artificial intelligence is often used to describe machines that mimic cognitive functions that humans associate with the human mind, such as learning and problem solving."
  }'
```

**Response:**
```json
{
  "success": true,
  "original_length": 456,
  "summary": "Artificial intelligence (AI) refers to machine intelligence, distinct from natural intelligence in humans and animals. It involves the study of intelligent agents that perceive their environment and act to achieve goals. The term is commonly used for machines that replicate human cognitive functions like learning and problem-solving.",
  "model": "gpt-4-deployment"
}
```

**Status Code:** `200 OK`

---

### 3. GET /health

Health check endpoint to verify the service is running.

**Request:**
```bash
curl -X GET https://YOUR-WEB-APP-NAME.azurewebsites.net/health
```

**Response:**
```json
{
  "status": "healthy"
}
```

**Status Code:** `200 OK`

---

## Error Handling

The API implements comprehensive error handling with appropriate HTTP status codes and error messages.

### Error Scenarios

#### 1. Empty or Invalid Prompt

**How to trigger:**
```bash
curl -X POST https://YOUR-WEB-APP-NAME.azurewebsites.net/prompt \
  -H "Content-Type: application/json" \
  -d '{"prompt": ""}'
```

**Response:**
```json
{
  "error": "Empty prompt",
  "message": "The 'prompt' field is required and cannot be empty"
}
```

**Status Code:** `400 Bad Request`

---

#### 2. Invalid JSON Body

**How to trigger:**
```bash
curl -X POST https://YOUR-WEB-APP-NAME.azurewebsites.net/prompt \
  -H "Content-Type: application/json" \
  -d 'invalid json'
```

**Response:**
```json
{
  "error": "Invalid request",
  "message": "Request body must be valid JSON"
}
```

**Status Code:** `400 Bad Request`

---

#### 3. Azure OpenAI Service Failure

**How to trigger:** 
- Configure incorrect API credentials
- Network issues with Azure OpenAI
- Rate limiting / quota exceeded

**Response:**
```json
{
  "error": "Azure OpenAI request failed",
  "message": "Error details from Azure OpenAI service"
}
```

**Status Code:** `503 Service Unavailable`

---

#### 4. Internal Server Error

**How to trigger:** 
- Unexpected exceptions during processing

**Response:**
```json
{
  "error": "Internal server error",
  "message": "Error details"
}
```

**Status Code:** `500 Internal Server Error`

---

## Deployment Information

### Architecture

The application is deployed on **Azure App Service** with the following components:

- **Runtime**: Python 3.11 on Linux
- **Web Server**: Gunicorn
- **Framework**: Flask
- **AI Service**: Azure OpenAI Service
- **Tier**: Basic (B1) App Service Plan

### Deployment Location

- **Resource Group**: `rg-openai-plugin-hw4`
- **Region**: West Europe
- **Service**: Azure App Service (Linux)

### Configuration Management

All secrets and configuration are stored as **Application Settings** in Azure App Service (not hardcoded):

- `AZURE_OPENAI_API_KEY` - API key for Azure OpenAI
- `AZURE_OPENAI_ENDPOINT` - Azure OpenAI endpoint URL
- `AZURE_OPENAI_DEPLOYMENT_NAME` - Name of the deployed model
- `AZURE_OPENAI_API_VERSION` - API version to use
- `PORT` - Application port (8000)

### How It's Deployed

1. **Infrastructure Creation**: Azure CLI creates Resource Group, App Service Plan, and Web App
2. **Code Deployment**: Application code is packaged as ZIP and deployed via Azure CLI
3. **Configuration**: Environment variables are set via Azure App Service Configuration
4. **Runtime**: Gunicorn serves the Flask application on port 8000

---

## Local Development

### Prerequisites

- Python 3.11+
- Azure OpenAI resource with a deployed model

### Setup

1. Clone the repository:
```bash
git clone https://github.com/YOUR-USERNAME/YOUR-REPO.git
cd YOUR-REPO/HW4
```

2. Create virtual environment:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

4. Create `.env` file from `.env.example`:
```bash
cp .env.example .env
```

5. Update `.env` with your Azure OpenAI credentials:
```env
AZURE_OPENAI_API_KEY=your_actual_api_key
AZURE_OPENAI_ENDPOINT=https://your-resource-name.openai.azure.com/
AZURE_OPENAI_DEPLOYMENT_NAME=your-deployment-name
AZURE_OPENAI_API_VERSION=2024-02-15-preview
PORT=8000
```

6. Run the application:
```bash
python app.py
```

The API will be available at `http://localhost:8000`

---

## Deployment Instructions

### Prerequisites

- Azure CLI installed and configured
- Azure subscription with access to Azure OpenAI
- Azure OpenAI resource created with a deployed model

### Deploy to Azure

1. Make the deployment script executable:
```bash
chmod +x deploy.sh
```

2. Run the deployment script:
```bash
./deploy.sh
```

3. The script will:
   - Create resource group
   - Create App Service Plan
   - Create Web App
   - Deploy the application
   - Output the public URL

4. Update the App Settings with your actual Azure OpenAI credentials:
```bash
az webapp config appsettings set \
  --name YOUR-WEB-APP-NAME \
  --resource-group rg-openai-plugin-hw4 \
  --settings \
    AZURE_OPENAI_API_KEY='your-actual-key' \
    AZURE_OPENAI_ENDPOINT='https://your-resource.openai.azure.com/' \
    AZURE_OPENAI_DEPLOYMENT_NAME='your-deployment-name'
```

5. Restart the web app:
```bash
az webapp restart \
  --name YOUR-WEB-APP-NAME \
  --resource-group rg-openai-plugin-hw4
```

---

## Testing the Deployed API

### Test /info endpoint:
```bash
curl https://YOUR-WEB-APP-NAME.azurewebsites.net/info
```

### Test /prompt endpoint:
```bash
curl -X POST https://YOUR-WEB-APP-NAME.azurewebsites.net/prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Cloud computing is the on-demand availability of computer system resources, especially data storage and computing power, without direct active management by the user. The term is generally used to describe data centers available to many users over the Internet."
  }'
```

### Test error handling:
```bash
# Empty prompt error
curl -X POST https://YOUR-WEB-APP-NAME.azurewebsites.net/prompt \
  -H "Content-Type: application/json" \
  -d '{"prompt": ""}'

# Invalid JSON error
curl -X POST https://YOUR-WEB-APP-NAME.azurewebsites.net/prompt \
  -H "Content-Type: application/json" \
  -d 'not valid json'
```

---

## Project Structure

```
HW4/
├── app.py                 # Main Flask application
├── requirements.txt       # Python dependencies
├── deploy.sh             # Azure deployment script
├── .env.example          # Environment variables template
├── .gitignore           # Git ignore file
└── README.md            # This file
```

---

## Technologies Used

- **Backend**: Python 3.11, Flask
- **AI Service**: Azure OpenAI (GPT-4 or GPT-3.5-Turbo)
- **Cloud Platform**: Azure App Service
- **Web Server**: Gunicorn
- **Dependencies**: openai, python-dotenv, Flask

---

## Author

Andra Criveanu
Cloud Computing Homework 4
