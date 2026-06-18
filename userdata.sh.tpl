cat <<EOF > /etc/systemd/system/schoolapp.service
[Unit]
Description=SchoolApp

[Service]
WorkingDirectory=/home/ec2-user/app
ExecStart=/usr/bin/dotnet /home/ec2-user/app/SchoolApp.dll

Environment=ASPNETCORE_URLS=http://0.0.0.0:5000
Environment=ConnectionStrings__DefaultConnection=server=${rds_endpoint};port=3306;database=schoolappdb;user=${db_user};password=${db_password};

Restart=always
User=ec2-user

[Install]
WantedBy=multi-user.target
EOF