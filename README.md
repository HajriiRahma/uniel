# 11:11 — Privacy-First Predictive Assistant

## What is 11:11?

**11:11** (formerly LifeLens) is a privacy-first mobile app that uses on-device AI to predict small everyday problems before they occur. Named "11:11" because we help you make wishes come true by preventing problems before they happen.

The app is designed especially for people with ADHD, but it's useful for everyone who wants to stay ahead of life's small annoyances.

### Problem It Solves
- 📄 Expiring documents (ID, passport, insurance)
- 💾 Running out of storage
- 📅 Calendar conflicts
- 💬 Overdue messages and responses
- 🔔 Smart nudges at the right time

## Key Principles

* **Privacy-first**: All processing is local; no automatic gallery scanning
* **User control**: Explicit opt-in per module; manual uploads for sensitive content
* **On-device AI**: Lightweight models (TensorFlow Lite / CoreML) and heuristics
* **No cloud dependency**: Everything runs on your device

## MVP Features

1. **Document expiry detection** (manual upload with OCR)
2. **Storage usage prediction** (local analytics)
3. **Calendar conflict detection** (calendar permission)
4. **Unanswered message nudges** (notification metadata or user-marked)
5. **Privacy settings & permission management**

## Tech Stack

### Mobile Development
* **React Native** (TypeScript) - Cross-platform development
* **Expo** - Development and build toolchain
* **TensorFlow Lite** - On-device ML models
* **ML Kit** - On-device OCR for document scanning
* **react-native-device-info** - Device information
* **react-native-permissions** - Permission management
* **MMKV / SQLite** - Local encrypted database

### DevOps & Infrastructure

#### Version Control
* **Git** - Source control and collaboration
* **GitHub** - Code hosting and CI/CD

#### Containerization & Orchestration
* **Docker** - Containerization of backend services (if needed)
* **Kubernetes (K8s)** - Container orchestration for scaling
  - Similar tools: Docker Swarm, Nomad, Amazon ECS

#### Configuration Management
* **Ansible** - Infrastructure as Code (IaC) for server configuration
  - Automates deployment and configuration
  - Uses YAML playbooks
  - Agentless architecture
  - Similar tools: Chef, Puppet, SaltStack

#### Cloud Platforms
* **AWS / Google Cloud / Azure** - Cloud infrastructure
* Services used:
  - Compute (EC2, Cloud Run, App Service)
  - Storage (S3, Cloud Storage, Blob Storage)
  - Databases (RDS, Cloud SQL, Azure SQL)
  - CDN (CloudFront, Cloud CDN, Azure CDN)

#### Development & Testing Tools
* **Ngrok** - Secure tunneling for local development
  - Exposes localhost to the internet
  - Useful for webhook testing
  - Provides HTTPS endpoints instantly
  - Similar tools: LocalTunnel, Serveo, Cloudflare Tunnel

### Linux Environment
* **Ubuntu/Debian** - Primary development servers
* **Bash/Shell scripting** - Automation
* **systemd** - Service management
* **nginx** - Reverse proxy and load balancer

## Project Structure

```
/11:11
  /android                # Android native code
  /ios                    # iOS native code
  /infrastructure         # DevOps and deployment
    /ansible              # Ansible playbooks
    /docker               # Docker configurations
    /k8s                  # Kubernetes manifests
    /scripts              # Deployment scripts
  /src
    /adapters             # Platform adapters
      CalendarAdapter.ts
      StorageAdapter.ts
      NotificationAdapter.ts
      DocumentAdapter.ts
    /predictors           # AI prediction engines
      StoragePredictor.ts
      MessagePredictor.ts
      DocumentPredictor.ts
    /components           # Reusable UI components
    /screens              # App screens
      Onboarding.tsx
      Dashboard.tsx
      UploadDocument.tsx
      Settings.tsx
    /services             # Core services
      PermissionService.ts
      LocalDB.ts
      MLService.ts
    App.tsx               # Main app entry
  /docs                   # Documentation
    SPEECH_ANTIGRAVITY_NGROK.md
    DEPLOYMENT.md
    ARCHITECTURE.md
  README.md               # This file
  package.json
  .gitignore
  Dockerfile
```

## Getting Started (Development)

### Prerequisites
```bash
# Install Node.js and npm/yarn
node --version  # Should be 18+

# Install Expo CLI
npm install -g expo-cli

# For iOS development (macOS only)
xcode-select --install

# For Android development
# Install Android Studio and set ANDROID_HOME
```

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/11-11.git
   cd 11-11
   ```

2. **Install dependencies**
   ```bash
   npm install
   # or
   yarn install
   ```

3. **Start development server**
   ```bash
   # Using Expo
   expo start
   
   # Or using React Native CLI
   npx react-native run-android
   npx react-native run-ios
   ```

### Using Ngrok for Testing

When testing webhooks or sharing your local development:

```bash
# Install ngrok
npm install -g ngrok

# Start your app on port 8081 (Expo default)
expo start

# In another terminal, expose it
ngrok http 8081

# You'll get a public URL like: https://abc123.ngrok.io
```

## DevOps Setup

### Docker Setup

```bash
# Build Docker image
docker build -t 11-11-app:latest .

# Run container
docker run -p 8081:8081 11-11-app:latest

# Push to registry
docker tag 11-11-app:latest your-registry/11-11-app:latest
docker push your-registry/11-11-app:latest
```

### Kubernetes Deployment

```bash
# Apply configurations
kubectl apply -f infrastructure/k8s/

# Check deployment status
kubectl get pods
kubectl get services

# View logs
kubectl logs -f deployment/11-11-app
```

### Ansible Automation

```bash
# Run playbook to configure servers
ansible-playbook -i infrastructure/ansible/inventory infrastructure/ansible/deploy.yml

# Check server status
ansible all -i infrastructure/ansible/inventory -m ping
```

## First Development Tasks

1. ✅ Set up project structure
2. ✅ Initialize Git repository
3. 🔲 Implement onboarding + privacy screens
4. 🔲 Implement StorageAdapter and store periodic samples
5. 🔲 Implement StoragePredictor (linear regression)
6. 🔲 Implement manual UploadDocument screen with OCR
7. 🔲 Implement CalendarAdapter + conflict detection
8. 🔲 Set up CI/CD pipeline
9. 🔲 Create Docker images
10. 🔲 Deploy to staging environment

## Privacy & Data Deletion

* All user data is stored locally and encrypted using industry-standard encryption
* **Zero server communication** for sensitive data
* "Delete all data" button removes:
  - All LocalDB entries
  - Uploaded images and documents
  - ML model cache
  - User preferences
* Complete transparency: users can export all their data

## Testing with Ngrok

For testing push notifications, webhooks, or sharing work with team:

```bash
# Expose your dev server
ngrok http 8081

# Use the provided URL for:
# - Testing OAuth callbacks
# - Webhook endpoints
# - Sharing with QA team
# - Mobile device testing
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style
* TypeScript strict mode enabled
* ESLint + Prettier for formatting
* Follow React Native best practices
* Write unit tests for predictors and adapters

## Technology Learning Resources

### Essential DevOps Skills

1. **Linux Fundamentals**
   - File system navigation
   - Process management
   - User and permission management
   - Shell scripting

2. **Git Version Control**
   - Branching strategies (GitFlow)
   - Rebasing and merging
   - Resolving conflicts
   - Git hooks for automation

3. **Docker**
   - Container basics
   - Dockerfile creation
   - Multi-stage builds
   - Docker Compose for local development

4. **Kubernetes**
   - Pods, Deployments, Services
   - ConfigMaps and Secrets
   - Ingress controllers
   - Helm charts

5. **Ansible**
   - Playbook structure
   - Inventory management
   - Roles and variables
   - Idempotent operations

6. **Cloud Platforms**
   - Infrastructure as Code (Terraform)
   - Serverless functions
   - CDN configuration
   - Monitoring and logging

## Deployment Pipeline

```
Developer → Git Push → GitHub Actions → Docker Build → 
Push to Registry → Kubernetes Deploy → Health Check → Live!
```

## License

MIT License - see LICENSE file for details

## Support

- 📧 Email: support@11-11.app
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/11-11/issues)
- 💬 Discussions: [GitHub Discussions](https://github.com/yourusername/11-11/discussions)

---

**Remember**: At 11:11, we believe in preventing problems before they happen. Make a wish, and let us handle the rest! ✨
