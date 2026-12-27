FROM ruby:3.3-slim

RUN apt-get update && apt-get install -y --no-install-recommends build-essential libsqlite3-dev && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY Gemfile ./
RUN bundle config set --local without test && bundle install
COPY . .
RUN useradd --create-home --uid 1000 --user-group arauto && mkdir -p /app/data && chown arauto /app/data
USER arauto
# Só informa a versão em Ajustes → Sobre; fica no fim para não invalidar o cache.
ARG ARAUTO_VERSION
ENV ARAUTO_VERSION=$ARAUTO_VERSION

EXPOSE 9292
CMD ["bundle", "exec", "rackup", "--host", "0.0.0.0", "--port", "9292"]
