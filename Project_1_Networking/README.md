# Project 1 – AWS Networking & Subnetting

This project demonstrates the creation of a basic AWS network using Terraform.
Resources created:
- VPC
- 2 Public Subnets
- 2 Private Subnets
- Internet Gateway (IGW)
- NAT Gateway
- Public and Private Route Tables

I created a single VPC (10.0.0.0/16) to host all subnets.
Two public subnets (10.0.1.0/24, 10.0.2.0/24) are associated with the Internet Gateway.
Two private subnets (10.0.3.0/24, 10.0.4.0/24) route internet traffic via the NAT Gateway.
Public and private route tables manage proper routing.
All resources are tagged with my name for easy identification.
