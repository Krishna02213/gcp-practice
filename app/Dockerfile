# Small Node image for Cloud Run.
FROM node:22-slim

# Work inside /app (created if missing).
WORKDIR /app

# Install dependencies first (cached unless package files change).
COPY package*.json ./
# Install the exact versions in package-lock.json, without dev packages.
RUN npm ci --omit=dev

# Copy the app code.
COPY server.js ./

# Tell Node libraries to run in production mode.
ENV NODE_ENV=production
# Document the port the app uses (this does not open it).
EXPOSE 8080
# Run as the non-root "node" user for better security.
USER node
# Command that starts the app when the container starts.
CMD ["node", "server.js"]
