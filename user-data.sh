#!/bin/bash
# WordPress LAMP Stack Installation Script for Amazon Linux 2023
# Following AWS Well-Architected Framework principles

set -e

# Update system
dnf update -y

# Install LAMP stack components
dnf install -y httpd mariadb105-server php8.2 php8.2-mysqlnd php8.2-gd php8.2-xml php8.2-mbstring php8.2-opcache

# Enable and start services
systemctl enable httpd mariadb
systemctl start httpd mariadb

# Secure MariaDB installation
mysql_secure_installation <<EOF

y
${db_password}
${db_password}
y
y
y
y
EOF

# Create WordPress database and user
mysql -u root -p${db_password} <<EOF
CREATE DATABASE ${db_name};
CREATE USER '${db_username}'@'localhost' IDENTIFIED BY '${db_password}';
GRANT ALL PRIVILEGES ON ${db_name}.* TO '${db_username}'@'localhost';
FLUSH PRIVILEGES;
EXIT;
EOF

# Download and configure WordPress
cd /var/www/html
wget https://wordpress.org/latest.tar.gz
tar xzf latest.tar.gz
cp -r wordpress/* .
rm -rf wordpress latest.tar.gz

# Set ownership and permissions
chown -R apache:apache /var/www/html/
chmod -R 755 /var/www/html/

# Configure WordPress
cp wp-config-sample.php wp-config.php
sed -i "s/database_name_here/${db_name}/" wp-config.php
sed -i "s/username_here/${db_username}/" wp-config.php
sed -i "s/password_here/${db_password}/" wp-config.php

# Generate WordPress salts and add to config
curl -s https://api.wordpress.org/secret-key/1.1/salt/ >> /tmp/wp-salts.txt
sed -i '/AUTH_KEY/,/NONCE_SALT/d' wp-config.php
sed -i "/<?php/r /tmp/wp-salts.txt" wp-config.php

# Configure Apache
cat > /etc/httpd/conf.d/wordpress.conf <<EOF
<Directory "/var/www/html">
    AllowOverride All
    Require all granted
</Directory>
EOF

# Enable mod_rewrite for pretty URLs
sed -i 's/LoadModule rewrite_module/#LoadModule rewrite_module/' /etc/httpd/conf.modules.d/00-base.conf
echo "LoadModule rewrite_module modules/mod_rewrite.so" >> /etc/httpd/conf.modules.d/00-base.conf

# Configure PHP settings for WordPress
cat >> /etc/php.ini <<EOF
upload_max_filesize = 64M
post_max_size = 64M
max_execution_time = 300
memory_limit = 256M
EOF

# Restart services to apply configurations
systemctl restart httpd mariadb

# Create a simple health check endpoint
cat > /var/www/html/health.php <<EOF
<?php
http_response_code(200);
echo json_encode([
    'status' => 'healthy',
    'timestamp' => date('c'),
    'server' => gethostname()
]);
?>
EOF

# Log successful installation
echo "WordPress LAMP stack installation completed at $(date)" >> /var/log/wordpress-install.log