# WCHM — production container.
# The full app source ships as wchm-src.tar.gz so its folder structure survives
# GitHub's web upload intact. We unpack it here, then build and run.
FROM node:20-slim

WORKDIR /app

ENV NEXT_TELEMETRY_DISABLED=1 \
    PORT=3000 \
    HOSTNAME=0.0.0.0 \
    DATABASE_URL=file:/data/wchm.db

# Unpack the app source (gzip — no extra packages needed)
COPY wchm-src.tar.gz /tmp/wchm-src.tar.gz
RUN tar -xzf /tmp/wchm-src.tar.gz -C /app && rm /tmp/wchm-src.tar.gz

# Install ALL deps incl. dev (Tailwind, TypeScript, etc. are needed to build).
# postinstall runs `prisma generate`.
RUN npm install --include=dev --no-audit --no-fund

# Build
RUN npx prisma generate && npm run build

# Runtime environment
ENV NODE_ENV=production

# Persistent data dir for the SQLite database
RUN mkdir -p /data
VOLUME /data

EXPOSE 3000
CMD ["npm", "start"]
