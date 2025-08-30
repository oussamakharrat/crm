# Vercel Deployment Script for CRM Application
# Deploys fullstack application to Vercel

param(
    [Parameter(Position=0)]
    [ValidateSet("deploy", "setup", "env", "logs", "help")]
    [string]$Command = "deploy"
)

# Colors for output
function Write-Status {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Write-Step {
    param([string]$Message)
    Write-Host "`n🔹 $Message" -ForegroundColor Cyan
}

# Check prerequisites
function Test-Prerequisites {
    Write-Step "Checking prerequisites..."
    
    # Check if Git is available
    try {
        git --version | Out-Null
        Write-Status "Git is available"
    }
    catch {
        Write-Error "Git is not installed. Please install Git first."
        return $false
    }
    
    # Check if Vercel CLI is available
    try {
        vercel --version | Out-Null
        Write-Status "Vercel CLI is available"
    }
    catch {
        Write-Warning "Vercel CLI is not installed. Installing now..."
        try {
            npm install -g vercel
            Write-Status "Vercel CLI installed successfully"
        }
        catch {
            Write-Error "Failed to install Vercel CLI. Please install manually: npm install -g vercel"
            return $false
        }
    }
    
    # Check if Node.js is available
    try {
        node --version | Out-Null
        Write-Status "Node.js is available"
    }
    catch {
        Write-Error "Node.js is not installed. Please install Node.js first."
        return $false
    }
    
    return $true
}

# Setup Vercel project
function Setup-Vercel {
    Write-Step "Setting up Vercel project..."
    
    try {
        # Check if already logged in
        $loginStatus = vercel whoami 2>$null
        if (-not $loginStatus) {
            Write-Warning "Not logged in to Vercel. Please login first:"
            vercel login
        } else {
            Write-Status "Already logged in to Vercel as: $loginStatus"
        }
        
        # Check if project is linked
        if (-not (Test-Path ".vercel")) {
            Write-Status "Initializing Vercel project..."
            vercel --yes
        } else {
            Write-Status "Vercel project already initialized"
        }
        
        Write-Status "Vercel setup completed!"
        
    }
    catch {
        Write-Error "Failed to setup Vercel: $_"
    }
}

# Set environment variables
function Set-EnvironmentVariables {
    Write-Step "Setting environment variables..."
    
    try {
        Write-Warning "You need to set these environment variables:"
        Write-Host "1. DATABASE_URL - Your PostgreSQL connection string" -ForegroundColor Yellow
        Write-Host "2. JWT_SECRET - Your JWT secret key" -ForegroundColor Yellow
        Write-Host "3. NODE_ENV - Set to 'production'" -ForegroundColor Yellow
        Write-Host "4. META_API_KEY - Your Meta API key (optional)" -ForegroundColor Yellow
        
        $setEnv = Read-Host "`nDo you want to set environment variables now? (y/n)"
        
        if ($setEnv -eq "y" -or $setEnv -eq "Y") {
            $databaseUrl = Read-Host "Enter your DATABASE_URL (PostgreSQL connection string)"
            if ($databaseUrl) {
                vercel env add DATABASE_URL
                Write-Status "DATABASE_URL added"
            }
            
            $jwtSecret = Read-Host "Enter your JWT_SECRET (or press Enter to generate one)"
            if (-not $jwtSecret) {
                $jwtSecret = -join ((65..90) + (97..122) | Get-Random -Count 32 | ForEach-Object {[char]$_})
                Write-Status "Generated JWT_SECRET: $jwtSecret"
            }
            vercel env add JWT_SECRET
            Write-Status "JWT_SECRET added"
            
            vercel env add NODE_ENV production
            Write-Status "NODE_ENV set to production"
            
            $metaApiKey = Read-Host "Enter your META_API_KEY (optional)"
            if ($metaApiKey) {
                vercel env add META_API_KEY
                Write-Status "META_API_KEY added"
            }
        }
        
        Write-Status "Environment variables setup completed!"
        
    }
    catch {
        Write-Error "Failed to set environment variables: $_"
    }
}

# Deploy to Vercel
function Deploy-Vercel {
    Write-Step "Deploying to Vercel..."
    
    try {
        # Check if project is set up
        if (-not (Test-Path ".vercel")) {
            Write-Warning "Vercel project not initialized. Running setup first..."
            Setup-Vercel
        }
        
        # Deploy
        Write-Status "Starting deployment..."
        vercel --prod
        
        Write-Status "Deployment completed successfully!"
        Write-Status "Your CRM application is now live on Vercel!"
        
    }
    catch {
        Write-Error "Failed to deploy to Vercel: $_"
    }
}

# View logs
function Show-Logs {
    Write-Step "Showing Vercel logs..."
    
    try {
        vercel logs
    }
    catch {
        Write-Error "Failed to show logs: $_"
    }
}

# Show help
function Show-Help {
    Write-Host "🚀 Vercel CRM Deployment Script" -ForegroundColor Magenta
    Write-Host "=================================" -ForegroundColor Magenta
    Write-Host ""
    Write-Host "Usage: .\deploy-vercel.ps1 [deploy|setup|env|logs|help]" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Commands:" -ForegroundColor Cyan
    Write-Host "  deploy  - Deploy application to Vercel" -ForegroundColor White
    Write-Host "  setup   - Initialize Vercel project" -ForegroundColor White
    Write-Host "  env     - Set environment variables" -ForegroundColor White
    Write-Host "  logs    - View Vercel logs" -ForegroundColor White
    Write-Host "  help    - Show this help message" -ForegroundColor White
    Write-Host ""
    Write-Host "Prerequisites:" -ForegroundColor Yellow
    Write-Host "  - Git installed" -ForegroundColor White
    Write-Host "  - Node.js installed" -ForegroundColor White
    Write-Host "  - Vercel account (will be created if needed)" -ForegroundColor White
    Write-Host "  - External PostgreSQL database" -ForegroundColor White
}

# Main script logic
function Main {
    switch ($Command) {
        "deploy" {
            if (Test-Prerequisites) {
                Deploy-Vercel
            }
        }
        "setup" {
            if (Test-Prerequisites) {
                Setup-Vercel
            }
        }
        "env" {
            if (Test-Prerequisites) {
                Set-EnvironmentVariables
            }
        }
        "logs" {
            Show-Logs
        }
        "help" {
            Show-Help
        }
        default {
            Write-Error "Unknown command: $Command"
            Show-Help
        }
    }
}

# Run main function
Main
