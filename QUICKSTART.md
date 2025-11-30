# Quick Start Guide - 11:11 App

## 🚀 Get Running in 5 Minutes

### Option 1: Docker Compose (Recommended)
```bash
# Clone and enter directory
git clone https://github.com/yourusername/11-11.git
cd 11-11

# Set up environment
cp .env.example .env
# Edit .env with your NGROK_AUTHTOKEN

# Start everything
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f app
```

**Access:**
- App: http://localhost:8081
- Ngrok Inspector: http://localhost:4040

### Option 2: Local Development
```bash
# Clone repository
git clone https://github.com/yourusername/11-11.git
cd 11-11

# Install dependencies
npm install

# Start development
npm start
```

### Option 3: Mobile Testing
```bash
# Install Expo CLI
npm install -g expo-cli

# Start Expo
expo start

# Scan QR code with Expo Go app
```

## 📱 Test on Your Phone

1. Install **Expo Go** app from App Store/Play Store
2. Run `npm start` on your computer
3. Scan the QR code
4. The app loads on your phone!

## 🔧 Using Ngrok

```bash
# Install ngrok
npm install -g ngrok

# Authenticate (get token from ngrok.com)
ngrok config add-authtoken YOUR_TOKEN

# Expose your local server
ngrok http 8081

# Share the HTTPS URL with anyone!
```

## 🐳 Docker Commands

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild
docker-compose up -d --build
```

## ☸️ Kubernetes Deployment

```bash
# Apply configuration
kubectl apply -f infrastructure/k8s/

# Check status
kubectl get pods -n production

# View logs
kubectl logs -f deployment/eleven-app -n production
```

## 🤖 Ansible Deployment

```bash
# Deploy to servers
ansible-playbook -i infrastructure/ansible/inventory \
  infrastructure/ansible/deploy.yml

# Check server status
ansible all -i infrastructure/ansible/inventory -m ping
```

## 🧪 Testing

```bash
# Run tests
npm test

# Run linter
npm run lint

# Type checking
npm run type-check
```

## 📚 Learn More

- [Full README](README.md)
- [Deployment Guide](docs/DEPLOYMENT.md)
- [Antigravity & Ngrok Speech](docs/SPEECH_ANTIGRAVITY_NGROK.md)
- [Contributing Guidelines](CONTRIBUTING.md)

## 🆘 Need Help?

- Check existing [GitHub Issues](https://github.com/yourusername/11-11/issues)
- Read the [FAQ](docs/FAQ.md)
- Email: support@11-11.app

---

**At 11:11, we believe in making your wishes come true by preventing problems before they happen! ✨**
