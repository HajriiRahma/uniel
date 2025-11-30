# Contributing to 11:11

Thank you for your interest in contributing to **11:11**! We welcome contributions from the community.

## Table of Contents
- [Code of Conduct](#code-of-conduct)
- [How to Contribute](#how-to-contribute)
- [Development Setup](#development-setup)
- [Submitting Changes](#submitting-changes)
- [Coding Standards](#coding-standards)
- [Testing](#testing)

## Code of Conduct

By participating in this project, you agree to be respectful, inclusive, and professional in all interactions.

## How to Contribute

1. **Fork the Repository**
   ```bash
   # Fork the repo on GitHub, then clone your fork
   git clone https://github.com/YOUR_USERNAME/11-11.git
   cd 11-11
   ```

2. **Create a Branch**
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b fix/bug-description
   ```

3. **Make Your Changes**
   - Write clean, well-documented code
   - Follow existing code style
   - Add tests for new features
   - Update documentation as needed

4. **Test Your Changes**
   ```bash
   npm test
   npm run lint
   npm run type-check
   ```

5. **Commit Your Changes**
   ```bash
   git add .
   git commit -m "feat: add amazing feature"
   ```

   Use conventional commit messages:
   - `feat:` for new features
   - `fix:` for bug fixes
   - `docs:` for documentation changes
   - `refactor:` for code refactoring
   - `test:` for adding tests
   - `chore:` for maintenance tasks

6. **Push to Your Fork**
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request**
   - Go to the original repository on GitHub
   - Click "New Pull Request"
   - Select your fork and branch
   - Provide a clear description of your changes

## Development Setup

### Prerequisites
- Node.js 18+
- npm or yarn
- Git
- (Optional) Docker for containerized development

### Installation
```bash
# Install dependencies
npm install

# Copy environment variables
cp .env.example .env

# Start development server
npm start
```

### Running with Docker
```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f
```

## Submitting Changes

### Pull Request Guidelines

- **Title**: Use a descriptive title that summarizes the change
- **Description**: Explain what changed and why
- **Screenshots**: Add screenshots for UI changes
- **Breaking Changes**: Clearly mark any breaking changes
- **Issue Reference**: Link to related issues using `Fixes #123`

### Review Process

1. Automated tests will run on your PR
2. A maintainer will review your code
3. Address any requested changes
4. Once approved, your PR will be merged

## Coding Standards

### TypeScript
- Use TypeScript strict mode
- Define proper types (avoid `any`)
- Use interfaces for object shapes
- Use enums for constants

### React Native
- Use functional components with hooks
- Avoid inline styles; use StyleSheet
- Extract reusable components
- Follow React Native best practices

### Naming Conventions
- **Files**: PascalCase for components (`UserProfile.tsx`)
- **Variables**: camelCase (`userName`)
- **Constants**: UPPER_SNAKE_CASE (`API_ENDPOINT`)
- **Interfaces**: PascalCase with `I` prefix (`IUser`)

### Code Style
```typescript
// Good ✅
interface IUserProfile {
  id: string;
  name: string;
  email: string;
}

const getUserProfile = async (userId: string): Promise<IUserProfile> => {
  const response = await api.get(`/users/${userId}`);
  return response.data;
};

// Bad ❌
const get_user = async (id: any) => {
  let response = await api.get('/users/' + id);
  return response.data;
};
```

### Comments
- Write self-documenting code
- Add comments for complex logic
- Document public APIs with JSDoc

```typescript
/**
 * Predicts storage usage for the next N days
 * @param historicalData - Array of past storage measurements
 * @param daysToPredict - Number of days to predict
 * @returns Predicted storage in bytes
 */
export const predictStorageUsage = (
  historicalData: StorageData[],
  daysToPredict: number
): number => {
  // Implementation...
};
```

## Testing

### Unit Tests
```bash
# Run all tests
npm test

# Run tests in watch mode
npm test -- --watch

# Run tests with coverage
npm test -- --coverage
```

### Writing Tests
```typescript
import { predictStorageUsage } from '../StoragePredictor';

describe('StoragePredictor', () => {
  it('should predict storage usage correctly', () => {
    const historicalData = [
      { date: '2025-01-01', bytes: 1000 },
      { date: '2025-01-02', bytes: 1100 },
      { date: '2025-01-03', bytes: 1200 },
    ];
    
    const prediction = predictStorageUsage(historicalData, 7);
    
    expect(prediction).toBeGreaterThan(1200);
    expect(prediction).toBeLessThan(2000);
  });
});
```

### Linting
```bash
# Run ESLint
npm run lint

# Fix auto-fixable issues
npm run lint -- --fix
```

## Project Structure

```
/11:11
  /src
    /adapters       # Platform adapters
    /predictors     # AI prediction engines
    /components     # Reusable UI components
    /screens        # Main app screens
    /services       # Core services
  /infrastructure
    /ansible        # Deployment automation
    /docker         # Docker configs
    /k8s            # Kubernetes manifests
  /docs             # Documentation
  /tests            # Test files
```

## Feature Requests

If you have ideas for new features:
1. Check existing issues to avoid duplicates
2. Open a new issue with the `enhancement` label
3. Describe the feature and its benefits
4. Wait for discussion before starting work

## Bug Reports

When reporting bugs:
1. Use the bug report template
2. Provide clear reproduction steps
3. Include environment details (OS, Node version, etc.)
4. Add screenshots or logs if applicable

## Questions?

- **GitHub Discussions**: For general questions
- **GitHub Issues**: For specific bugs or features
- **Email**: dev@11-11.app

Thank you for contributing to 11:11! 🎉
