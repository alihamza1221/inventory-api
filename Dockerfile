FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production

# Copy the manifests first so dependencies are cached between builds
COPY package*.json ./
RUN npm ci --omit=dev

COPY src ./src

USER node
EXPOSE 3000
CMD ["node", "src/server.js"]
