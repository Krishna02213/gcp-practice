# Small Node image for Cloud Run.
FROM node:22-slim

WORKDIR /app

# Install dependencies first (cached unless package files change).
COPY package*.json ./
RUN npm ci --omit=dev

# Copy the app code.
COPY server.js ./

ENV NODE_ENV=production
EXPOSE 8080
USER node
CMD ["node", "server.js"]
