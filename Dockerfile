
FROM php:8.2-apache

# Installation des dépendances système
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libicu-dev \
    libzip-dev \
    && docker-php-ext-install \
    pdo_mysql \
    intl \
    opcache \
    zip \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Installation de Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Répertoire de travail
WORKDIR /var/www/html

# Copie du projet
COPY . .

# Installation des dépendances de production
RUN composer install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader \
    --no-scripts

# Permissions Symfony
RUN chown -R www-data:www-data var \
    && chmod -R 775 var

# Configuration Apache pour Symfony
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public

RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' \
    /etc/apache2/sites-available/000-default.conf \
    /etc/apache2/apache2.conf

# Configuration des routes Symfony avec Apache
RUN printf '<Directory ${APACHE_DOCUMENT_ROOT}>\n\
    AllowOverride None\n\
    Require all granted\n\
    FallbackResource /index.php\n\
</Directory>\n' >> /etc/apache2/apache2.conf

EXPOSE 80

CMD ["apache2-foreground"]
