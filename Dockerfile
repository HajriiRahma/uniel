# Multi-stage Dockerfile for 11:11 App

# Stage 1: Build stage
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files
COPY package.json yarn.lock* package-lock.json* ./

# Install dependencies
RUN npm ci --production=false

# Copy source code
COPY . .

# Build the app (if needed for web or backend services)
RUN npm run build || echo "No build step defined"

# Stage 2: Production stage
FROM node:18-alpine AS production

WORKDIR /app

# Install only production dependencies
COPY package.json yarn.lock* package-lock.json* ./
RUN npm ci --production=true

# Copy built artifacts from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/src ./src
COPY --from=builder /app/infrastructure ./infrastructure

# Expose port for Expo/development server
EXPOSE 8081

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s \
  CMD node -e "require('http').get('http://localhost:8081', (r) => { process.exit(r.statusCode === 200 ? 0 : 1); });"

# Set environment
ENV NODE_ENV=production

# Start the application
CMD ["npm", "start"]

# Labels for container metadata
LABEL org.opencontainers.image.title="11:11 App" \
      org.opencontainers.image.description="Privacy-first predictive assistant" \
      org.opencontainers.image.version="0.1.0" \
      org.opencontainers.image.vendor="11:11 Team"
