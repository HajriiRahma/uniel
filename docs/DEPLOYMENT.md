# 11:11 App - Deployment Guide

## Table of Contents
- [Prerequisites](#prerequisites)
- [Local Development](#local-development)
- [Docker Deployment](#docker-deployment)
- [Kubernetes Deployment](#kubernetes-deployment)
- [Ansible Automation](#ansible-automation)
- [CI/CD Pipeline](#cicd-pipeline)
- [Ngrok for Testing](#ngrok-for-testing)
- [Monitoring](#monitoring)

---

## Prerequisites

### Required Tools
```bash
# Node.js and npm
node --version  # >= 18.x
npm --version   # >= 9.x

# Git
git --version

# Docker
docker --version
docker-compose --version

# Kubernetes (kubectl)
kubectl version --client

# Ansible
ansible --version  # >= 2.9

# Ngrok (optional, for testing)
ngrok version
```

### Environment Setup
```bash
# Clone repository
git clone https://github.com/yourusername/11-11.git
cd 11-11

# Install dependencies
npm install

# Copy environment template
cp .env.example .env

# Edit .env with your configuration
nano .env
```

---

## Local Development

### Standard Method
```bash
# Start Metro bundler
npm start

# In separate terminals:
# For Android
npm run android

# For iOS (macOS only)
npm run ios

# For Web
npm run web
```

### Using Docker Compose
```bash
# Start all services (app + db + redis + ngrok)
docker-compose up -d

# View logs
docker-compose logs -f app

# Stop services
docker-compose down
```

### Access Points
- **Expo DevTools**: http://localhost:19002
- **App**: http://localhost:8081
- **Ngrok Inspector**: http://localhost:4040

---

## Docker Deployment

### Build Image
```bash
# Build production image
docker build -t 11-11-app:v1.0.0 .

# Tag for registry
docker tag 11-11-app:v1.0.0 your-registry.com/11-11-app:v1.0.0

# Push to registry
docker push your-registry.com/11-11-app:v1.0.0
```

### Run Container
```bash
# Run in detached mode
docker run -d \
  --name 11-11-app \
  -p 8081:8081 \
  -e NODE_ENV=production \
  --restart unless-stopped \
  11-11-app:v1.0.0

# Check logs
docker logs -f 11-11-app

# Stop container
docker stop 11-11-app
```

### Multi-Container Setup
```bash
# Use docker-compose for complete stack
docker-compose -f docker-compose.prod.yml up -d

# Scale application
docker-compose -f docker-compose.prod.yml up -d --scale app=3
```

---

## Kubernetes Deployment

### Prerequisites
```bash
# Ensure kubectl is configured
kubectl cluster-info

# Create namespace
kubectl create namespace production
```

### Deploy Application
```bash
# Apply all Kubernetes manifests
kubectl apply -f infrastructure/k8s/

# Or apply individually
kubectl apply -f infrastructure/k8s/deployment.yaml
kubectl apply -f infrastructure/k8s/service.yaml
kubectl apply -f infrastructure/k8s/ingress.yaml

# Check deployment status
kubectl get deployments -n production
kubectl get pods -n production
kubectl get services -n production
```

### Manage Deployments
```bash
# Scale deployment
kubectl scale deployment eleven-app --replicas=5 -n production

# Update image
kubectl set image deployment/eleven-app \
  eleven-app=your-registry/11-11-app:v1.1.0 \
  -n production

# Rollback deployment
kubectl rollout undo deployment/eleven-app -n production

# Check rollout status
kubectl rollout status deployment/eleven-app -n production
```

### View Logs
```bash
# Logs from all pods
kubectl logs -l app=eleven-app -n production

# Logs from specific pod
kubectl logs <pod-name> -n production

# Stream logs
kubectl logs -f deployment/eleven-app -n production
```

### Debug
```bash
# Describe pod
kubectl describe pod <pod-name> -n production

# Execute command in pod
kubectl exec -it <pod-name> -n production -- /bin/sh

# Port forward for local access
kubectl port-forward deployment/eleven-app 8081:8081 -n production
```

---

## Ansible Automation

### Setup Ansible Control Node

```bash
# Install Ansible (Ubuntu/Debian)
sudo apt update
sudo apt install ansible -y

# Install required collections
ansible-galaxy collection install community.docker
ansible-galaxy collection install community.general
```

### Configure Inventory

Edit `infrastructure/ansible/inventory`:
```ini
[app_servers]
prod-1 ansible_host=your-server-ip ansible_user=ubuntu

[all:vars]
ansible_python_interpreter=/usr/bin/python3
```

### SSH Key Setup
```bash
# Generate SSH key if needed
ssh-keygen -t rsa -b 4096

# Copy key to servers
ssh-copy-id ubuntu@your-server-ip

# Test connection
ansible all -i infrastructure/ansible/inventory -m ping
```

### Deploy Application
```bash
# Dry run (check mode)
ansible-playbook -i infrastructure/ansible/inventory \
  infrastructure/ansible/deploy.yml \
  --check

# Deploy to production
ansible-playbook -i infrastructure/ansible/inventory \
  infrastructure/ansible/deploy.yml

# Deploy to specific host
ansible-playbook -i infrastructure/ansible/inventory \
  infrastructure/ansible/deploy.yml \
  --limit prod-1

# Deploy with verbose output
ansible-playbook -i infrastructure/ansible/inventory \
  infrastructure/ansible/deploy.yml \
  -vvv
```

### Common Ansible Tasks
```bash
# Update application only
ansible-playbook -i infrastructure/ansible/inventory \
  infrastructure/ansible/deploy.yml \
  --tags update

# Restart services
ansible app_servers -i infrastructure/ansible/inventory \
  -m systemd -a "name=docker state=restarted" \
  --become

# Check disk space
ansible all -i infrastructure/ansible/inventory \
  -m shell -a "df -h"

# Gather facts
ansible all -i infrastructure/ansible/inventory \
  -m setup
```

---

## CI/CD Pipeline

### GitHub Actions

Create `.github/workflows/deploy.yml`:
```yaml
name: Deploy 11:11 App

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: 18
      - run: npm ci
      - run: npm test
      - run: npm run lint

  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build Docker image
        run: docker build -t ${{ secrets.REGISTRY }}/11-11-app:${{ github.sha }} .
      - name: Push to registry
        run: |
          echo ${{ secrets.DOCKER_PASSWORD }} | docker login -u ${{ secrets.DOCKER_USERNAME }} --password-stdin
          docker push ${{ secrets.REGISTRY }}/11-11-app:${{ github.sha }}

  deploy:
    needs: build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - name: Deploy to Kubernetes
        run: |
          kubectl set image deployment/eleven-app \
            eleven-app=${{ secrets.REGISTRY }}/11-11-app:${{ github.sha }} \
            -n production
```

---

## Ngrok for Testing

### Installation
```bash
# Install via npm
npm install -g ngrok

# Or download from https://ngrok.com/download

# Authenticate (get token from https://dashboard.ngrok.com)
ngrok config add-authtoken YOUR_AUTHTOKEN
```

### Usage

#### Basic HTTP Tunnel
```bash
# Expose local development server
ngrok http 8081

# Custom subdomain (requires paid plan)
ngrok http 8081 --subdomain=my-11-11-app

# With authentication
ngrok http 8081 --basic-auth="user:password"
```

#### With Docker Compose
Already configured in `docker-compose.yml`:
```bash
# Start all services including ngrok
docker-compose up -d

# View ngrok URL
docker-compose logs ngrok

# Access ngrok web interface
open http://localhost:4040
```

#### Testing Webhooks
```bash
# Start ngrok
ngrok http 8081

# Copy the HTTPS URL (e.g., https://abc123.ngrok.io)
# Use this URL in external services (Stripe, GitHub, etc.)

# View requests in real-time
open http://localhost:4040/inspect/http
```

#### Configuration File
Create `~/.ngrok2/ngrok.yml`:
```yaml
authtoken: YOUR_AUTHTOKEN
region: us
tunnels:
  app:
    proto: http
    addr: 8081
    subdomain: my-11-11-app
  api:
    proto: http
    addr: 3000
```

Start named tunnels:
```bash
ngrok start app api
```

---

## Monitoring

### Health Checks
```bash
# Application health
curl http://localhost:8081/health

# Kubernetes health
kubectl get componentstatuses
```

### Logs
```bash
# Docker logs
docker logs -f 11-11-app

# Kubernetes logs
kubectl logs -f deployment/eleven-app -n production

# System logs (on server)
journalctl -u docker -f
```

### Metrics
```bash
# Docker stats
docker stats 11-11-app

# Kubernetes metrics
kubectl top nodes
kubectl top pods -n production
```

---

## Troubleshooting

### Common Issues

#### Port Already in Use
```bash
# Find process using port 8081
lsof -i :8081
# Or on Windows
netstat -ano | findstr :8081

# Kill process
kill -9 <PID>
```

#### Docker Build Fails
```bash
# Clear Docker cache
docker system prune -a

# Build without cache
docker build --no-cache -t 11-11-app:latest .
```

#### Kubernetes Pod CrashLoopBackOff
```bash
# Check pod logs
kubectl logs <pod-name> -n production

# Describe pod for events
kubectl describe pod <pod-name> -n production

# Check resource limits
kubectl describe nodes
```

#### Ansible Connection Failed
```bash
# Test SSH connection
ssh -i ~/.ssh/id_rsa ubuntu@server-ip

# Test Ansible ping
ansible all -i infrastructure/ansible/inventory -m ping -vvv

# Check Python interpreter
ansible all -i infrastructure/ansible/inventory -m shell -a "which python3"
```

---

## Security Best Practices

1. **Environment Variables**: Never commit secrets to Git
2. **SSH Keys**: Use SSH keys for server access
3. **Docker Registry**: Use private registries for production images
4. **Kubernetes Secrets**: Use for sensitive configuration
5. **Ngrok**: Only use in development; never in production
6. **Firewall**: Configure UFW/iptables on servers
7. **HTTPS**: Always use SSL certificates in production

---

## Rollback Procedures

### Docker
```bash
# Tag and push previous version
docker tag 11-11-app:v1.0.0 your-registry/11-11-app:rollback
docker push your-registry/11-11-app:rollback

# Deploy previous version
docker pull your-registry/11-11-app:v1.0.0
docker stop 11-11-app
docker rm 11-11-app
docker run -d --name 11-11-app your-registry/11-11-app:v1.0.0
```

### Kubernetes
```bash
# Rollback to previous revision
kubectl rollout undo deployment/eleven-app -n production

# Rollback to specific revision
kubectl rollout undo deployment/eleven-app --to-revision=2 -n production

# Check rollout history
kubectl rollout history deployment/eleven-app -n production
```

### Ansible
```bash
# Deploy previous version
ansible-playbook -i infrastructure/ansible/inventory \
  infrastructure/ansible/deploy.yml \
  -e "app_version=v1.0.0"
```

---

## Support

For deployment issues, check:
- GitHub Issues: https://github.com/yourusername/11-11/issues
- Documentation: https://github.com/yourusername/11-11/wiki
- Email: devops@11-11.app

---

**Last Updated**: 2025-11-30
