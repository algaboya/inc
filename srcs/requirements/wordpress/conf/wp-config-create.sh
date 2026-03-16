#!/bin/sh
set -e

if ! php -m | grep -q Phar; then
    echo "Installing php8-phar..."
    apk add --no-cache php8-phar
fi

until php -r "
    \$host = 'mariadb';
    \$user = getenv('DB_USER');
    \$pass = getenv('DB_PASS');
    \$db = getenv('DB_NAME');
    \$conn = new mysqli(\$host, \$user, \$pass, \$db);
    if (\$conn->connect_error) {
        die(1);
    } else {
        \$conn->close();
    }
" > /dev/null 2>&1; do
    echo "Waiting for MariaDB..."
    sleep 2 
done

if [ ! -f /var/www/wp-config.php ]; then
    cat << EOF > /var/www/wp-config.php
<?php
define( 'DB_NAME', '${DB_NAME}' );
define( 'DB_USER', '${DB_USER}' );
define( 'DB_PASSWORD', '${DB_PASS}' );
define( 'DB_HOST', 'mariadb' );
define( 'DB_CHARSET', 'utf8' );
define( 'DB_COLLATE', '' );
define('FS_METHOD','direct');
\$table_prefix = 'wp_';
define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
define('WP_DEBUG_DISPLAY', true);
define( 'WP_REDIS_HOST', 'redis' );
define( 'WP_REDIS_PORT', 6379 );
define( 'WP_REDIS_TIMEOUT', 1 );
define( 'WP_REDIS_READ_TIMEOUT', 1 );
define( 'WP_REDIS_DATABASE', 0 );
if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}
require_once ABSPATH . 'wp-settings.php';
EOF
    chmod 640 /var/www/wp-config.php
fi

if [ ! -x /usr/local/bin/wp ]; then
    wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    chmod +x wp-cli.phar
    mv wp-cli.phar /usr/local/bin/wp
    echo "CLI intslled successfully"
fi

echo "Installing WordPress..."
if wp core install \
    --path=/var/www \
    --url="$DNS_NAME" \
    --title="My WordPress Site" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASS" \
    --admin_email="$WP_ADMIN_EMAIL" \
    --skip-email \
    --allow-root
then
    echo "WordPress installed successfully"
fi

echo "Creating regular user..."
if wp user create "$WP_REGULAR_USER" "$WP_REGULAR_EMAIL" \
    --role=subscriber \
    --user_pass="$WP_REGULAR_PASS" \
    --path=/var/www \
    --allow-root
then
    echo "User created"
fi

exec /usr/sbin/php-fpm82 -F
