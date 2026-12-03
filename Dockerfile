# ==========================================
# Estágio 1: Build do Flutter Web
# ==========================================
FROM ghcr.io/cirruslabs/flutter:stable AS builder

WORKDIR /app

RUN git config --global --add safe.directory /sdks/flutter \
    && flutter channel stable \
    && flutter upgrade --force \
    && flutter config --enable-web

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
