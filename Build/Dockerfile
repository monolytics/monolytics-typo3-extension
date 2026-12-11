# PHP with intl, which TYPO3 needs, zip, which Tailor needs to pack a release,
# and Composer. sandbox.sh passes the PHP image, pinned by digest.
ARG PHP_IMAGE
FROM composer:2.11.3@sha256:faffbcaa22e8687143d4d26d474105f78a9ab13cd2835e3292b52d2768d75e50 AS composer

FROM ${PHP_IMAGE}
RUN apt-get update \
  && apt-get install -y --no-install-recommends libicu-dev libzip-dev unzip \
  && docker-php-ext-install intl zip \
  && rm -rf /var/lib/apt/lists/*
COPY --from=composer /usr/bin/composer /usr/bin/composer
