#!/bin/bash
# Deploy script for 11:11 App to development environment
# Usage: ./deploy-dev.sh

set -e

echo "🚀 Starting deployment to DEV environment..."

# Configuration
APP_NAME="11-11-app"
DOCKER_REGISTRY="${DOCKER_REGISTRY:-localhost:5000}"
VERSION="${VERSION:-dev-latest}"
NAMESPACE="development"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed"
        exit 1
    fi
    
    if ! command -v kubectl &> /dev/null; then
        log_warn "kubectl is not installed (skipping K8s deployment)"
    fi
    
    log_info "Prerequisites check passed ✅"
}

# Build Docker image
build_image() {
    log_info "Building Docker image..."
    docker build -t ${APP_NAME}:${VERSION} .
    
    if [ $? -eq 0 ]; then
        log_info "Docker build successful ✅"
    else
        log_error "Docker build failed ❌"
        exit 1
    fi
}

# Tag and push image
push_image() {
    log_info "Tagging and pushing image..."
    
    docker tag ${APP_NAME}:${VERSION} ${DOCKER_REGISTRY}/${APP_NAME}:${VERSION}
    docker push ${DOCKER_REGISTRY}/${APP_NAME}:${VERSION}
    
    if [ $? -eq 0 ]; then
        log_info "Image pushed successfully ✅"
    else
        log_error "Image push failed ❌"
        exit 1
    fi
}

# Deploy to Kubernetes
deploy_k8s() {
    if command -v kubectl &> /dev/null; then
        log_info "Deploying to Kubernetes..."
        
        # Create namespace if it doesn't exist
        kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -
        
        # Apply manifests
        kubectl apply -f infrastructure/k8s/ -n ${NAMESPACE}
        
        # Update image
        kubectl set image deployment/${APP_NAME} \
            ${APP_NAME}=${DOCKER_REGISTRY}/${APP_NAME}:${VERSION} \
            -n ${NAMESPACE}
        
        # Wait for rollout
        kubectl rollout status deployment/${APP_NAME} -n ${NAMESPACE}
        
        log_info "Kubernetes deployment successful ✅"
    else
        log_warn "Skipping Kubernetes deployment"
    fi
}

# Deploy using Docker Compose
deploy_compose() {
    log_info "Deploying with Docker Compose..."
    
    docker-compose down
    docker-compose up -d
    
    if [ $? -eq 0 ]; then
        log_info "Docker Compose deployment successful ✅"
    else
        log_error "Docker Compose deployment failed ❌"
        exit 1
    fi
}

# Health check
health_check() {
    log_info "Running health check..."
    
    RETRIES=10
    RETRY_INTERVAL=5
    
    for i in $(seq 1 $RETRIES); do
        if curl -f http://localhost:8081/health &> /dev/null; then
            log_info "Health check passed ✅"
            return 0
        fi
        
        log_warn "Health check attempt $i/$RETRIES failed, retrying in ${RETRY_INTERVAL}s..."
        sleep $RETRY_INTERVAL
    done
    
    log_error "Health check failed after $RETRIES attempts ❌"
    return 1
}

# Main deployment flow
main() {
    log_info "========================================="
    log_info "11:11 App - Development Deployment"
    log_info "========================================="
    
    check_prerequisites
    build_image
    
    # Choose deployment method
    if [ "$1" == "k8s" ]; then
        push_image
        deploy_k8s
    else
        deploy_compose
    fi
    
    health_check
    
    log_info "========================================="
    log_info "✨ Deployment completed successfully! ✨"
    log_info "========================================="
    log_info "Access the app at: http://localhost:8081"
    log_info "Ngrok inspector: http://localhost:4040"
}

# Run main function
main "$@"
