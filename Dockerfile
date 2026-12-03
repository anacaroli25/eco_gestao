# ==========================================
# Estágio 1: Build do Flutter Web (Flutter 3.50.1 / Dart 3.14.0)
# ==========================================
FROM debian:bookworm-slim AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    unzip \
    xz-utils \
    ca-certificates \
    libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.1-stable.tar.xz \
    | tar -xJ -C /opt \
    && git config --global --add safe.directory /opt/flutter

ENV PATH="/opt/flutter/bin:${PATH}"

RUN flutter config --no-analytics --enable-web

WORKDIR /app

COPY pubspec.yaml ./
RUN flutter pub get

COPY . .

ARG SUPABASE_URL=""
ARG SUPABASE_ANON_KEY=""
ARG GEMINI_API_KEY=""

RUN printf "SUPABASE_URL=%s\nSUPABASE_ANON_KEY=%s\nGEMINI_API_KEY=%s\n" \
    "$SUPABASE_URL" "$SUPABASE_ANON_KEY" "$GEMINI_API_KEY" > .env \
    && flutter build web --release

# ==========================================
# Estágio 2: Servidor Nginx leve para produção
# ==========================================
FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/build/web /usr/share/nginx/html

# Garante preenchimento do assets/.env caso as variáveis sejam injetadas em runtime pelo Easypanel
RUN printf '%s\n' \
    '#!/bin/sh' \
    'if [ -n "$SUPABASE_URL" ] || [ -n "$SUPABASE_ANON_KEY" ] || [ -n "$GEMINI_API_KEY" ]; then' \
    '  printf "SUPABASE_URL=%s\nSUPABASE_ANON_KEY=%s\nGEMINI_API_KEY=%s\n" "${SUPABASE_URL:-}" "${SUPABASE_ANON_KEY:-}" "${GEMINI_API_KEY:-}" > /usr/share/nginx/html/assets/.env' \
    'fi' > /docker-entrypoint.d/40-ecogestao-env.sh \
    && chmod +x /docker-entrypoint.d/40-ecogestao-env.sh

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
