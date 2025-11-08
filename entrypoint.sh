#!/usr/bin/env bash
set -e

# Wait for MySQL
until mysqladmin ping -h"${MYSQL_HOST}" -P"${MYSQL_PORT}" --silent; do
  echo "Waiting for MySQL at ${MYSQL_HOST}:${MYSQL_PORT}..."
  sleep 2
done

# Prepare DB
bundle exec rails db:create db:migrate

# Boot API
exec bundle exec rails server -b 0.0.0.0 -p 3000