FROM node:20-alpine AS builder

WORKDIR /app
RUN npm install -g create-next-app@16.0.6
RUN create-next-app myapp \
  --yes \
  --use-npm \
  --js \
  --app \
  --no-eslint \
  --no-tailwind

WORKDIR /app/myapp
RUN echo "module.exports = { output: 'standalone' };" > next.config.js

RUN npm install
RUN npm run build


FROM node:20-alpine AS runner

RUN apk add --no-cache openssl
RUN addgroup -S ctf && adduser -S ctf -G ctf
WORKDIR /app
ENV NODE_ENV=production

COPY flag.txt /
RUN RAND=$(openssl rand -hex 32) && mv /flag.txt /flag-$RAND.txt
COPY --from=builder /app/myapp/.next/standalone ./
COPY --from=builder /app/myapp/.next/static ./.next/static
COPY --from=builder /app/myapp/public ./public

RUN chown -R ctf:ctf /app
USER ctf

EXPOSE 3000
CMD ["node", "server.js"]

