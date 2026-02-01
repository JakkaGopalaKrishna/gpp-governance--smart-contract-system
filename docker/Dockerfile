# Use official Node.js LTS
FROM node:18-alpine

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apk add --no-cache git bash

# Copy package files first (better caching)
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy entire project
COPY . .

# Compile contracts by default
RUN npx hardhat compile

# Default command (can be overridden by docker-compose)
CMD ["npx", "hardhat", "test"]
