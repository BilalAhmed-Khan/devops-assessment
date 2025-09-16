# Step 1: Build React app (multi-stage)
FROM node:20-alpine AS build
WORKDIR /app

# Copy only package files first to leverage layer caching
COPY devops-react-app/package*.json ./
RUN npm ci --omit=dev

# Copy source code
COPY devops-react-app/ ./

# Build production assets
RUN npm run build

# Step 2: Serve build with nginx
FROM nginx:alpine AS production

# Install curl for healthcheck
RUN apk add --no-cache curl

# Copy built assets
COPY --from=build /app/build /usr/share/nginx/html

# Optional: custom nginx config can be copied if provided
# COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# Basic health check to ensure nginx is serving content
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD curl -f http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
