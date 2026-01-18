#!/bin/bash

# Azure OpenAI Plugin Deployment Script
# This script creates and deploys the Text Summarizer Plugin to Azure

set -e  # Exit on error

# Configuration Variables
RESOURCE_GROUP="rg-openai-plugin-hw4"
LOCATION="westeurope"
APP_SERVICE_PLAN="plan-openai-plugin"
WEB_APP_NAME="text-summarizer-plugin-$(date +%s)"  # Unique name with timestamp
OPENAI_RESOURCE_NAME="openai-hw4-resource"
DEPLOYMENT_NAME="gpt-4-deployment"

echo "========================================="
echo "Azure OpenAI Plugin Deployment Script"
echo "========================================="
echo ""

# Login to Azure (if not already logged in)
echo "Checking Azure login status..."
az account show > /dev/null 2>&1 || az login

# Create Resource Group
echo "Creating resource group: $RESOURCE_GROUP in $LOCATION..."
az group create \
    --name $RESOURCE_GROUP \
    --location $LOCATION

# Note: Azure OpenAI creation requires special access/approval
# You need to create the Azure OpenAI resource manually in the portal
# or use an existing one. Uncomment below if you have permissions:

# echo "Creating Azure OpenAI resource: $OPENAI_RESOURCE_NAME..."
# az cognitiveservices account create \
#     --name $OPENAI_RESOURCE_NAME \
#     --resource-group $RESOURCE_GROUP \
#     --location $LOCATION \
#     --kind OpenAI \
#     --sku S0 \
#     --yes

# Create App Service Plan (Linux, Basic tier)
echo "Creating App Service Plan: $APP_SERVICE_PLAN..."
az appservice plan create \
    --name $APP_SERVICE_PLAN \
    --resource-group $RESOURCE_GROUP \
    --location $LOCATION \
    --is-linux \
    --sku B1

# Create Web App
echo "Creating Web App: $WEB_APP_NAME..."
az webapp create \
    --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --plan $APP_SERVICE_PLAN \
    --runtime "PYTHON:3.11"

# Configure startup command
echo "Configuring startup command..."
az webapp config set \
    --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --startup-file "gunicorn --bind=0.0.0.0:8000 app:app"

# Configure App Settings (Environment Variables)
# IMPORTANT: Replace these values with your actual Azure OpenAI credentials
echo "Configuring application settings..."
echo "⚠️  IMPORTANT: You need to update these settings with your actual Azure OpenAI credentials!"
echo ""

# You need to set these manually after deployment or replace with your actual values:
az webapp config appsettings set \
    --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --settings \
        AZURE_OPENAI_API_KEY="YOUR_ACTUAL_API_KEY" \
        AZURE_OPENAI_ENDPOINT="https://YOUR_RESOURCE_NAME.openai.azure.com/" \
        AZURE_OPENAI_DEPLOYMENT_NAME="YOUR_DEPLOYMENT_NAME" \
        AZURE_OPENAI_API_VERSION="2024-02-15-preview" \
        PORT="8000" \
        SCM_DO_BUILD_DURING_DEPLOYMENT="true"

# Deploy application code
echo "Deploying application code..."
cd "$(dirname "$0")"
zip -r deploy.zip . -x "*.git*" -x "deploy.zip" -x ".env"

az webapp deployment source config-zip \
    --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --src deploy.zip

rm deploy.zip

# Get the app URL
APP_URL=$(az webapp show \
    --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --query defaultHostName \
    --output tsv)

echo ""
echo "========================================="
echo "Deployment Complete!"
echo "========================================="
echo ""
echo "Web App Name: $WEB_APP_NAME"
echo "URL: https://$APP_URL"
echo ""
echo "API Endpoints:"
echo "  - GET  https://$APP_URL/info"
echo "  - POST https://$APP_URL/prompt"
echo "  - GET  https://$APP_URL/health"
echo ""
echo "⚠️  NEXT STEPS:"
echo "1. Go to Azure Portal"
echo "2. Navigate to your Azure OpenAI resource"
echo "3. Get your API Key and Endpoint"
echo "4. Update the Web App configuration with actual values:"
echo "   az webapp config appsettings set \\"
echo "     --name $WEB_APP_NAME \\"
echo "     --resource-group $RESOURCE_GROUP \\"
echo "     --settings \\"
echo "       AZURE_OPENAI_API_KEY='your-actual-key' \\"
echo "       AZURE_OPENAI_ENDPOINT='https://your-resource.openai.azure.com/' \\"
echo "       AZURE_OPENAI_DEPLOYMENT_NAME='your-deployment-name'"
echo ""
echo "5. Restart the web app:"
echo "   az webapp restart --name $WEB_APP_NAME --resource-group $RESOURCE_GROUP"
echo ""
