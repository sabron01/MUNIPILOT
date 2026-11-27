FROM node:22-alpine

WORKDIR /app

COPY ["package.json", "./package.json"]
RUN npm install --omit=optional --omit=dev --no-audit --no-fund

COPY auth.js db.js server.js ./
COPY public ./public
COPY scripts ./scripts
COPY storage ./storage

ENV NODE_ENV=production

EXPOSE 3001

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD node -e "fetch('http://127.0.0.1:3001/api/health').then(r=>{if(!r.ok)process.exit(1)}).catch(()=>process.exit(1))"

CMD ["npm", "start"]
