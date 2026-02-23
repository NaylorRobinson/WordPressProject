# ═══════════════════════════════════════════════════════════════
#  CLOUD MIGRATION PROJECT — STEP BY STEP GUIDE
#  Follow these steps IN ORDER
#  Take screenshots at every marked point for proof
# ═══════════════════════════════════════════════════════════════


# ════════════════════════════════════════════════════════════════
#  PHASE 1 — INFRASTRUCTURE
# ════════════════════════════════════════════════════════════════

# ── STEP 1: Deploy EC2 with Terraform ───────────────────────────
# Run these in PowerShell from your wordpress-project folder

    cd C:\Users\kwako\code\wordpress-project
    terraform init
    terraform plan
    terraform apply

# After apply finishes copy down:
#   ec2_public_ip   → your server IP
#   wordpress_url   → open this in browser at the end
#   ssh_command     → use this to connect

# 📸 SCREENSHOT 1: AWS Console → EC2 → Instances
# Show the wordpress-server instance running


# ── STEP 2: SSH into EC2 ────────────────────────────────────────
# Run this in PowerShell on your LOCAL machine:

    ssh -i "C:\GameKeys.pem" ubuntu@YOUR_EC2_IP

# 📸 SCREENSHOT 2: Terminal showing successful SSH connection
# You should see: ubuntu@ip-xxx-xxx-xxx-xxx:~$


# ════════════════════════════════════════════════════════════════
#  PHASE 2 — SERVER SETUP
#  Run all these commands INSIDE the SSH session
# ════════════════════════════════════════════════════════════════

# ── STEP 3: Update Ubuntu ────────────────────────────────────────
    sudo apt update && sudo apt upgrade -y

# Wait for this to finish — it may take 2-3 minutes
# 📸 SCREENSHOT 3: Terminal showing update complete


# ── STEP 4: Install Apache ───────────────────────────────────────
    sudo apt install apache2 -y

# 📸 SCREENSHOT 4: Terminal showing Apache installed successfully


# ── STEP 5: Install PHP ──────────────────────────────────────────
    sudo apt install php libapache2-mod-php php-mysql -y

# 📸 SCREENSHOT 5: Terminal showing PHP installed successfully


# ── STEP 6: Install MySQL ────────────────────────────────────────
    sudo apt install mysql-server -y

# 📸 SCREENSHOT 6: Terminal showing MySQL installed successfully


# ── STEP 7: Start and Enable Services ───────────────────────────
    sudo systemctl start apache2
    sudo systemctl start mysql
    sudo systemctl enable apache2
    sudo systemctl enable mysql


# ── STEP 8: Check Status of Apache and MySQL ────────────────────
    sudo systemctl status apache2
    sudo systemctl status mysql

# 📸 SCREENSHOT 7: Both showing active (running) in green


# ════════════════════════════════════════════════════════════════
#  PHASE 3 — SECURITY
# ════════════════════════════════════════════════════════════════

# ── STEP 9: Secure MySQL ─────────────────────────────────────────
    sudo mysql_secure_installation

# It will ask you several questions — answer like this:
#   Would you like to setup VALIDATE PASSWORD component? → N
#   New password: → type a strong password and remember it!
#   Re-enter new password: → type it again
#   Remove anonymous users? → Y
#   Disallow root login remotely? → Y
#   Remove test database? → Y
#   Reload privilege tables? → Y

# 📸 SCREENSHOT 8: Terminal showing MySQL secure installation complete


# ════════════════════════════════════════════════════════════════
#  PHASE 4 — WORDPRESS INSTALLATION
# ════════════════════════════════════════════════════════════════

# ── STEP 10: Download WordPress ──────────────────────────────────
    wget https://wordpress.org/latest.tar.gz

# 📸 SCREENSHOT 9: Terminal showing WordPress downloaded


# ── STEP 11: Extract WordPress Files ────────────────────────────
    tar -xvzf latest.tar.gz


# ── STEP 12: Move WordPress Files to Apache Directory ───────────
    sudo mv wordpress/* /var/www/html/

# 📸 SCREENSHOT 10: Terminal showing files moved successfully


# ── STEP 13: Set Permissions ─────────────────────────────────────
    sudo chown -R www-data:www-data /var/www/html/
    sudo chmod -R 755 /var/www/html/


# ════════════════════════════════════════════════════════════════
#  PHASE 5 — DATABASE SETUP
# ════════════════════════════════════════════════════════════════

# ── STEP 14: Log into MySQL ──────────────────────────────────────
    sudo mysql -u root -p

# Enter the password you set in Step 9


# ── STEP 15: Create WordPress Database ──────────────────────────
    CREATE DATABASE wordpress_db;


# ── STEP 16: Create Database User ───────────────────────────────
    CREATE USER 'wordpress_user'@'localhost' IDENTIFIED BY 'StrongPassword123!';
    GRANT ALL PRIVILEGES ON wordpress_db.* TO 'wordpress_user'@'localhost';
    FLUSH PRIVILEGES;
    EXIT;

# 📸 SCREENSHOT 11: Terminal showing database and user created
# Make sure you screenshot BEFORE typing EXIT


# ════════════════════════════════════════════════════════════════
#  PHASE 6 — WORDPRESS CONFIGURATION
# ════════════════════════════════════════════════════════════════

# ── STEP 17: Rename Config File ──────────────────────────────────
    sudo mv /var/www/html/wp-config-sample.php /var/www/html/wp-config.php


# ── STEP 18: Edit wp-config.php ──────────────────────────────────
    sudo nano /var/www/html/wp-config.php

# Find these three lines and update them:
#
#   define('DB_NAME', 'wordpress_db');
#   define('DB_USER', 'wordpress_user');
#   define('DB_PASSWORD', 'StrongPassword123!');
#
# Press Ctrl+O to save
# Press Enter to confirm
# Press Ctrl+X to exit

# 📸 SCREENSHOT 12: nano open showing the updated DB lines


# ── STEP 19: Restart Apache ──────────────────────────────────────
    sudo systemctl restart apache2


# ── STEP 20: Delete Default Apache Page ─────────────────────────
    sudo rm /var/www/html/index.html


# ════════════════════════════════════════════════════════════════
#  PHASE 7 — LAUNCH
# ════════════════════════════════════════════════════════════════

# ── STEP 21: Access WordPress in Browser ────────────────────────
# Open your browser and go to:
    http://YOUR_EC2_PUBLIC_IP

# You will see the WordPress setup page
# Fill in:
#   Site Title: whatever you want
#   Username: admin
#   Password: something strong
#   Email: your email

# Click Install WordPress
# Log in and you will see the WordPress dashboard

# 📸 SCREENSHOT 13: WordPress setup page in browser
# 📸 SCREENSHOT 14: WordPress dashboard after logging in


# ════════════════════════════════════════════════════════════════
#  DECOMM — Destroy When Done
# ════════════════════════════════════════════════════════════════
# Run this in PowerShell when you are finished to avoid charges:

    terraform destroy
