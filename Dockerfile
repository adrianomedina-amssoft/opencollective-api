FROM node:24-trixie
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends postgresql-client && rm -rf /var/lib/apt/lists/*
COPY package*.json .npmrc ./
COPY scripts/postinstall.sh scripts/postinstall.sh
RUN sed -i 's/\r$//' scripts/postinstall.sh && SKIP_POSTINSTALL=1 HUSKY=0 npm ci
COPY . .
RUN find scripts -name '*.sh' -exec sed -i 's/\r$//' {} +
RUN npm run build
ENV NODE_ENV=production
EXPOSE 3060
CMD ["sh", "-c", "sh scripts/bootstrap-production.sh && exec node dist/index.js"]
