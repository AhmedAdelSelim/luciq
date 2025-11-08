FROM ruby:3.4.7

RUN apt-get update -qq && apt-get install -y \
    build-essential \
    libpq-dev \
    curl \
    default-mysql-client \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock* /app/
RUN bundle install

COPY . /app

EXPOSE 3000
