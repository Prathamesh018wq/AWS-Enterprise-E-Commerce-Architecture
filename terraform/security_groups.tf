
# ALB Security Group

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Allow HTTP traffic to ALB"
  vpc_id      = aws_vpc.main.id


  tags = merge(local.common_tags, {
    Name = "${var.project_name}-alb-sg"
  })
}

# Application Security Group

resource "aws_security_group" "app" {
  name        = "${var.project_name}-app-sg"
  description = "Allow traffic only from ALB"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-app-sg"
  })
}

# Database Security Group

resource "aws_security_group" "db" {
  name        = "${var.project_name}-db-sg"
  description = "Allow MySQL only from application layer"
  vpc_id      = aws_vpc.main.id

  egress = []

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-db-sg"
  })
}

# ALB Inbound HTTP

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP from internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# ALB to Application

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id
  description                  = "Forward traffic to application"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# Application Inbound from ALB

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  description                  = "Allow traffic from ALB only"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# Application to Database

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.db.id
  description                  = "Allow MySQL traffic to database"
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}

# Database Inbound from Application

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  description                  = "Allow MySQL from application only"
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}


# Application outbound HTTP

resource "aws_vpc_security_group_egress_rule" "app_http" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  description       = "Allow HTTP outbound"
}

# Application outbound HTTPS

resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "Allow HTTPS outbound"
}
