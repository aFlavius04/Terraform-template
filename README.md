# AWS Modular Infrastructure (3-Tier Architecture)

## Overview
This repository contains a production-ready Infrastructure as Code (IaC) solution using **Terraform**. It demonstrates a modular approach to provisioning a secure, scalable 3-tier architecture on AWS.

## Architecture Highlights
* **Security First:** Implements a **Bastion Host** pattern. Application servers (Nginx/Grafana) do not expose SSH to the public internet.
* **Modular Design:** Uses reusable modules (`compute`, `networking`) with dependency injection, adhering to DRY (Don't Repeat Yourself) principles.
* **Security Group Chaining:** Traffic flow is strictly controlled via Security Group references, not just CIDR blocks.
* **Immutable Infrastructure:** Server configuration is handled via `cloud-init` (user_data) for automatic bootstrapping.

## Project Structure
* `modules/`: Contains the reusable blueprints.
* `environments/dev/`: The concrete implementation for the Development environment.

## Technologies
* Terraform
* AWS (VPC, EC2, Security Groups)
* Bash (Bootstrapping)
* Nginx & Grafana (Workloads)