# GitHub Setup Guide for 11:11 App

## 🎯 Quick GitHub Upload (3 Steps)

### Step 1: Create GitHub Repository

1. Go to **[github.com/new](https://github.com/new)**
2. Fill in:
   - **Repository name**: `11-11` or `1111`
   - **Description**: `Privacy-first predictive assistant app using on-device AI`
   - **Visibility**: Public (or Private if you prefer)
   - ⚠️ **DO NOT** check any boxes (no README, no .gitignore, no license)
3. Click **"Create repository"**

### Step 2: Connect Local to GitHub

Open **PowerShell** or **Terminal** in your project folder (`c:\Users\hajri\1111`) and run:

```bash
# Add GitHub as the remote repository
git remote add origin https://github.com/YOUR_USERNAME/11-11.git

# Verify the remote was added
git remote -v
```

**Replace `YOUR_USERNAME`** with your actual GitHub username!

### Step 3: Push to GitHub

```bash
# Rename branch to 'main' (optional, if you prefer 'main' over 'master')
git branch -M main

# Push your code to GitHub
git push -u origin main

# Or if keeping 'master' branch:
git push -u origin master
```

---

## ✅ Verification

After pushing, visit your repository at:
```
https://github.com/YOUR_USERNAME/11-11
```

You should see:
- ✅ Beautiful README displayed
- ✅ All project files
- ✅ Organized folder structure
- ✅ Professional documentation

---

## 🔐 Authentication Options

### Option 1: HTTPS (Recommended for Beginners)

When you push, GitHub will ask for credentials:
- **Username**: Your GitHub username
- **Password**: Use a **Personal Access Token** (not your account password!)

#### Creating a Personal Access Token:
1. Go to **[github.com/settings/tokens](https://github.com/settings/tokens)**
2. Click **"Generate new token"** → **"Generate new token (classic)"**
3. Give it a name: `11-11 App Development`
4. Check scopes: `repo` (full control)
5. Click **"Generate token"**
6. **Copy the token** (you won't see it again!)
7. Use this token as your password when pushing

### Option 2: SSH (For Advanced Users)

```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your_email@example.com"

# Add SSH key to ssh-agent
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# Copy public key
cat ~/.ssh/id_ed25519.pub

# Add to GitHub:
# Go to github.com/settings/keys → New SSH key
# Paste the key and save

# Use SSH remote URL:
git remote set-url origin git@github.com:YOUR_USERNAME/11-11.git
```

---

## 📋 Daily Git Workflow

### Making Changes

```bash
# Check what changed
git status

# See detailed changes
git diff

# Stage specific file
git add README.md

# Or stage all changes
git add .

# Commit with message
git commit -m "feat: add new feature"

# Push to GitHub
git push
```

### Commit Message Conventions

Use these prefixes:
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `style:` - Code style (formatting, no logic change)
- `refactor:` - Code restructuring
- `test:` - Adding tests
- `chore:` - Maintenance tasks

**Examples:**
```bash
git commit -m "feat: add document expiry detection"
git commit -m "fix: resolve calendar conflict bug"
git commit -m "docs: update deployment guide"
```

### Viewing History

```bash
# See commit history
git log

# Compact view
git log --oneline

# With graph
git log --graph --oneline --all

# Last 5 commits
git log -n 5
```

---

## 🌿 Branching Strategy

### Create a Feature Branch

```bash
# Create and switch to new branch
git checkout -b feature/document-scanner

# Or using newer syntax
git switch -c feature/document-scanner

# List all branches
git branch

# Push branch to GitHub
git push -u origin feature/document-scanner
```

### Merge Feature Back to Main

```bash
# Switch to main branch
git checkout main

# Pull latest changes
git pull

# Merge feature branch
git merge feature/document-scanner

# Push to GitHub
git push

# Delete local branch (optional)
git branch -d feature/document-scanner

# Delete remote branch (optional)
git push origin --delete feature/document-scanner
```

---

## 🔄 Pull Requests

### Creating a Pull Request

1. Push your feature branch:
   ```bash
   git push -u origin feature/document-scanner
   ```

2. Go to your GitHub repository
3. Click **"Compare & pull request"**
4. Fill in:
   - **Title**: `feat: Add document scanner functionality`
   - **Description**: Explain what changed and why
5. Click **"Create pull request"**

### Reviewing and Merging

1. Review the changes
2. Add comments if needed
3. Click **"Merge pull request"**
4. Click **"Confirm merge"**
5. Optionally delete the branch

---

## 🚀 GitHub Actions (CI/CD)

Create `.github/workflows/ci.yml`:

```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [main, master]
  pull_request:
    branches: [main, master]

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
        run: docker build -t 11-11-app .
```

This will:
- ✅ Run tests on every push
- ✅ Run linter
- ✅ Build Docker image
- ✅ Show status on pull requests

---

## 📊 Repository Settings

### Add Description & Topics

1. Go to your repository
2. Click ⚙️ (settings gear) next to "About"
3. Add:
   - **Description**: `Privacy-first predictive assistant app`
   - **Website**: `https://11-11.app` (if you have one)
   - **Topics**: `react-native`, `docker`, `kubernetes`, `ansible`, `ai`, `privacy`, `adhd`, `productivity`, `mobile-app`

### Enable GitHub Pages (for documentation)

1. Go to **Settings** → **Pages**
2. Source: **Deploy from a branch**
3. Branch: `main` / `docs` folder
4. Your docs will be live at: `https://YOUR_USERNAME.github.io/11-11/`

---

## 🔒 Security Best Practices

### Never Commit Secrets!

```bash
# Before committing, always check:
git status

# Make sure these are in .gitignore:
# - .env (environment variables)
# - *.key, *.pem (keys)
# - secrets.yaml (Kubernetes secrets)
# - .vault_pass (Ansible vault password)
```

### Use Environment Variables

Instead of hardcoding:
```javascript
// ❌ Bad
const API_KEY = "sk_live_abc123";

// ✅ Good
const API_KEY = process.env.API_KEY;
```

### GitHub Secrets

For CI/CD, use GitHub Secrets:
1. Go to **Settings** → **Secrets and variables** → **Actions**
2. Click **"New repository secret"**
3. Add secrets like:
   - `DOCKER_USERNAME`
   - `DOCKER_PASSWORD`
   - `NGROK_AUTHTOKEN`

---

## 🐛 Common Issues & Solutions

### Issue: "Permission denied (publickey)"

**Solution**: Set up SSH key or use HTTPS with personal access token

### Issue: "Remote origin already exists"

**Solution**:
```bash
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/11-11.git
```

### Issue: "Failed to push some refs"

**Solution**: Pull first, then push
```bash
git pull origin main --rebase
git push
```

### Issue: "Merge conflict"

**Solution**:
```bash
# Open conflicted files in editor
# Look for conflict markers: <<<<<<<, =======, >>>>>>>
# Edit to resolve conflicts
# Then:
git add .
git commit -m "fix: resolve merge conflicts"
git push
```

---

## 📈 Repository Badges

Add badges to your README for a professional look:

```markdown
![GitHub stars](https://img.shields.io/github/stars/YOUR_USERNAME/11-11)
![GitHub forks](https://img.shields.io/github/forks/YOUR_USERNAME/11-11)
![GitHub issues](https://img.shields.io/github/issues/YOUR_USERNAME/11-11)
![License](https://img.shields.io/github/license/YOUR_USERNAME/11-11)
![Build Status](https://github.com/YOUR_USERNAME/11-11/workflows/CI/badge.svg)
```

---

## 🎯 Quick Reference Commands

```bash
# Daily Commands
git status              # Check status
git add .               # Stage all changes
git commit -m "msg"     # Commit changes
git push                # Push to GitHub
git pull                # Pull from GitHub

# Branching
git branch              # List branches
git checkout -b name    # Create branch
git merge name          # Merge branch

# Undo Changes
git reset HEAD~1        # Undo last commit (keep changes)
git reset --hard HEAD~1 # Undo last commit (discard changes)
git checkout -- file    # Discard file changes

# Remote
git remote -v           # Show remotes
git remote add origin URL   # Add remote
git remote set-url origin URL  # Change remote URL

# Logs
git log                 # View commit history
git log --oneline       # Compact view
git show commit-id      # Show specific commit
```

---

## 🌟 Next Steps After Pushing

1. ✅ **Add a beautiful README** (already done!)
2. ✅ **Set up GitHub Actions** for CI/CD
3. ✅ **Invite collaborators** (Settings → Collaborators)
4. ✅ **Protect main branch** (Settings → Branches → Add rule)
5. ✅ **Add issue templates** (.github/ISSUE_TEMPLATE/)
6. ✅ **Create project board** (Projects → New project)
7. ✅ **Enable discussions** (Settings → Features → Discussions)

---

## 📞 Help & Resources

- **GitHub Docs**: [docs.github.com](https://docs.github.com)
- **Git Docs**: [git-scm.com/doc](https://git-scm.com/doc)
- **GitHub Skills**: [skills.github.com](https://skills.github.com)
- **Git Cheat Sheet**: [education.github.com/git-cheat-sheet](https://education.github.com/git-cheat-sheet-education.pdf)

---

## ✅ Checklist

- [ ] GitHub account created
- [ ] Repository created on GitHub
- [ ] Git configured locally
- [ ] Remote origin added
- [ ] Code pushed to GitHub
- [ ] README displays correctly
- [ ] Repository description added
- [ ] Topics/tags added
- [ ] License visible
- [ ] .gitignore working
- [ ] No secrets committed
- [ ] Collaborators invited (if needed)
- [ ] Branch protection enabled (optional)
- [ ] CI/CD set up (optional)

---

**You're now ready to collaborate on GitHub! 🎉**

### Your Repository URL:
```
https://github.com/YOUR_USERNAME/11-11
```

**Happy coding!** 🚀
