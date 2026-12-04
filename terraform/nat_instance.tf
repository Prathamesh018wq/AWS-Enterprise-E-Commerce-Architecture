
# ==========================================
# NAT INSTANCE - ENTERPRISE ECOMMERCE
# AWS Region: ap-southeast-2
# ==========================================

# 1. Discover latest Amazon Linux 2023 AMI

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 2. NAT Instance Security Group

resource "aws_security_group" "nat" {
  name        = "${var.project_name}-nat-sg"
  description = "NAT Instance security group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from private application subnets"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"

    cidr_blocks = [
      "10.20.11.0/24",
      "10.20.12.0/24"
    ]
  }

  ingress {
    description = "HTTPS from private application subnets"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"

    cidr_blocks = [
      "10.20.11.0/24",
      "10.20.12.0/24"
    ]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nat-sg"
    Tier = "Network"
  })
}

# 3. NAT EC2 Instance

resource "aws_instance" "nat" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.nat.id]
  associate_public_ip_address = true

  # Required for NAT forwarding
  source_dest_check = false

  # Replace instance when user data changes
  user_data_replace_on_change = true

  # 4. NAT Bootstrap Configuration

  user_data = <<-EOF
    #!/bin/bash
    set -eux

    dnf install -y iptables

    cat > /usr/local/sbin/configure-nat.sh <<'SCRIPT'
    #!/bin/bash
    set -eu

    sysctl -w net.ipv4.ip_forward=1

    IFACE=$(ip -o -4 route show default | awk '{print $5; exit}')

    # Configure NAT masquerading
    iptables -t nat -C POSTROUTING -o "$IFACE" -j MASQUERADE 2>/dev/null || \
    iptables -t nat -A POSTROUTING -o "$IFACE" -j MASQUERADE

    # Allow private application traffic to internet
    for CIDR in 10.20.11.0/24 10.20.12.0/24; do

      iptables -C FORWARD -s "$CIDR" -o "$IFACE" -j ACCEPT 2>/dev/null || \
      iptables -A FORWARD -s "$CIDR" -o "$IFACE" -j ACCEPT

      iptables -C FORWARD -d "$CIDR" -i "$IFACE" \
        -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT 2>/dev/null || \
      iptables -A FORWARD -d "$CIDR" -i "$IFACE" \
        -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

    done
    SCRIPT

    chmod +x /usr/local/sbin/configure-nat.sh

    # Enable IPv4 forwarding permanently
    echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/99-nat.conf

    # Create systemd service for reboot persistence
    cat > /etc/systemd/system/nat-setup.service <<'UNIT'
    [Unit]
    Description=Configure NAT Instance
    After=network-online.target
    Wants=network-online.target

    [Service]
    Type=oneshot
    ExecStart=/usr/local/sbin/configure-nat.sh
    RemainAfterExit=yes

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable nat-setup.service

    /usr/local/sbin/configure-nat.sh
  EOF

  # Secure instance metadata
  metadata_options {
    http_tokens = "required"
  }

  # Encrypted root storage
  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nat-instance"
    Tier = "Network"
  })
}

# 5. Private Application Route to NAT

resource "aws_route" "app_internet" {
  route_table_id         = aws_route_table.app.id
  destination_cidr_block = "0.0.0.0/0"

  network_interface_id = aws_instance.nat.primary_network_interface_id
}
