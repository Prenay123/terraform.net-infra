#!/bin/bash

# Update packages
dnf update -y

# Install nginx
dnf install nginx unzip -y

# Install AWS CLI if needed
dnf install awscli -y

# # Install .NET Runtime 8
# rpm -Uvh https://packages.microsoft.com/config/centos/7/packages-microsoft-prod.rpm
# dnf install dotnet-runtime-8.0 -y

# Install Microsoft Repository
rpm -Uvh https://packages.microsoft.com/config/centos/7/packages-microsoft-prod.rpm

# Install ASP.NET Core Runtime
dnf install aspnetcore-runtime-8.0 -y

# Create app directory
mkdir -p /home/ec2-user/app

# Download application from S3
aws s3 cp s3://schoolapp-artifacts/publish.zip /tmp/publish.zip

# Extract application
unzip /tmp/publish.zip -d /home/ec2-user/app

# Configure nginx
cat <<EOF > /etc/nginx/conf.d/schoolapp.conf
server {
    listen 80;

    location / {
        proxy_pass http://localhost:5000;

        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# Start nginx
systemctl enable nginx
systemctl restart nginx

# Create systemd service
cat <<EOF > /etc/systemd/system/schoolapp.service
[Unit]
Description=SchoolApp

[Service]
WorkingDirectory=/home/ec2-user/app
ExecStart=/usr/bin/dotnet /home/ec2-user/app/SchoolApp.dll
Restart=always
User=ec2-user
Environment=ASPNETCORE_URLS=http://0.0.0.0:5000

[Install]
WantedBy=multi-user.target
EOF

# Enable application service
systemctl daemon-reload
systemctl enable schoolapp
systemctl start schoolapp