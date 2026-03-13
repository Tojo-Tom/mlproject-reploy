#!/bin/bash
# ==========================================
# EC2 Deployment Script for Flask ML App
# OS: Ubuntu Server 22.04 LTS (Recommended)
# ==========================================

# 1. Update the system and install dependencies
sudo apt update
sudo apt upgrade -y
sudo apt install python3-pip python3-dev build-essential libssl-dev libffi-dev python3-setuptools python3-venv nginx -y

# 2. Clone your repository (Replace with your actual GitHub repo URL if it's private, you'll need a PAT)
git clone https://github.com/Tojo-Tom/mlproject-reploy.git
cd mlproject-reploy

# 3. Create and activate a virtual environment
python3 -m venv venv
source venv/bin/activate

# 4. Install project requirements 
# (Assuming you create a requirements.txt with: pip freeze > requirements.txt locally before pushing)
pip install wheel
pip install gunicorn flask
# pip install -r requirements.txt  <-- Uncomment if you push a requirements.txt

# 5. Test Gunicorn locally (Press Ctrl+C to exit if it works)
# gunicorn --bind 0.0.0.0:5000 app:app

# 6. Create a Systemd service file for Gunicorn to run in the background
sudo bash -c 'cat > /etc/systemd/system/mlapp.service << EOF
[Unit]
Description=Gunicorn instance to serve Flask ML App
After=network.target

[Service]
User=ubuntu
Group=www-data
WorkingDirectory=/home/ubuntu/mlproject-reploy
Environment="PATH=/home/ubuntu/mlproject-reploy/venv/bin"
ExecStart=/home/ubuntu/mlproject-reploy/venv/bin/gunicorn --workers 3 --bind unix:/home/ubuntu/mlproject-reploy/mlapp.sock -m 007 wsgi:app

[Install]
WantedBy=multi-user.target
EOF'

# Note for Step 6: Since your app file is app.py, you need a quick wsgi.py file to bridge it.
echo "from app import app" > wsgi.py

# 7. Start and enable the Gunicorn service
sudo systemctl start mlapp
sudo systemctl enable mlapp

# 8. Configure Nginx to proxy requests to Gunicorn
sudo bash -c 'cat > /etc/nginx/sites-available/mlapp << EOF
server {
    listen 80;
    server_name YOUR_EC2_PUBLIC_IP_OR_DOMAIN; # <--- Replace this!

    location / {
        include proxy_params;
        proxy_pass http://unix:/home/ubuntu/mlproject-reploy/mlapp.sock;
    }
}
EOF'

# 9. Enable the Nginx configuration
sudo ln -s /etc/nginx/sites-available/mlapp /etc/nginx/sites-enabled
# Remove default nginx config to avoid conflicts
sudo rm /etc/nginx/sites-enabled/default 

# 10. Test and restart Nginx
sudo nginx -t
sudo systemctl restart nginx
sudo ufw allow 'Nginx Full'

echo "Deployment configuration setup complete. Ensure your EC2 Security Group allows inbound HTTP (Port 80) traffic."
