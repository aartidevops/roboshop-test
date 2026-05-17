# Catalogue service — Node.js
# Uses the official roboshop catalogue image as base
# Source: https://github.com/roboshop-devops-project/catalogue
FROM node:20-alpine

WORKDIR /app

# Copy application code (add your actual code here)
# For now, this uses a minimal pass-through to the roboshop image
COPY package*.json ./
RUN npm install --production

COPY . .

EXPOSE 8080

# Health endpoint expected by Kubernetes probes
HEALTHCHECK --interval=30s --timeout=5s \
  CMD wget -qO- http://localhost:8080/health || exit 1

CMD ["node", "server.js"]
