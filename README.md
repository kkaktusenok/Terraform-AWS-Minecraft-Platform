# Terraform + Packer: Minecraft server on AWS

A PaperMC 1.21.10 server on EC2, built as a golden AMI with Packer and deployed with Terraform.

## What it does

- **Packer** builds an Ubuntu 20.04 AMI with Java 21, PaperMC and a systemd service that starts on boot.
- **Terraform** creates the VPC, public and private subnets, internet gateway, security group, SSH key and EC2 instance.
- **Elastic IP** keeps the server address the same when the instance is replaced.
- **SSH** is open to a single address: by default the public IPv4 of the machine running Terraform. Minecraft (25565) is open to everyone.

## Limitations

- The world is stored on the instance disk. **Replacing the instance (for example, with a new AMI) deletes it**, so copy `/minecraft` off the server first.
- Replacing the instance disconnects the players.
- State is local by default. It contains the private SSH key, so never commit it.

## Requirements

Terraform 1.6+, Packer 1.7+ and an AWS CLI profile.

## Deploy

1. Set `aws_profile` in `packer/minecraft.json`, then build the image and note the AMI ID:
   ```bash
   cd packer
   packer plugins install github.com/hashicorp/amazon
   packer build minecraft.json
   cd ..
   ```
2. Create `terraform.tfvars`:
   ```hcl
   region  = "us-west-1"
   profile = "YOUR_AWS_PROFILE_NAME"
   ami_id  = "ami-..."
   ```
3. Change the bucket name in `s3bucket.tf` (S3 names are globally unique), then deploy:
   ```bash
   terraform init
   terraform apply
   ```

The `public_ip` output is the server address, and `ssh_command` is ready to paste.

## Remote state (optional)

`s3bucket.tf` creates a versioned private bucket for state. After the first apply, copy `backend.tf.example` to `backend.tf`, fill it in and run `terraform init -migrate-state`.

## Update the server

Edit `packer/minecraft.json`, build a new AMI, back up the world, set the new `ami_id` and run `terraform apply`. Terraform starts the new instance, moves the Elastic IP to it and removes the old one.

## Roadmap

- World on a separate EBS volume that survives replacement
- Scheduled world backups to S3

## Screenshots

Packer build:

<img width="1131" height="562" alt="image" src="https://github.com/user-attachments/assets/065dbbb8-1248-44da-80fb-d5776f37952f" />

Terraform apply:

<img width="1345" height="544" alt="image" src="https://github.com/user-attachments/assets/a1b2fa52-cec9-4a2c-b983-2554f7fb38ab" />

## Cleanup

```bash
terraform destroy
```

The AMI and its snapshot are created by Packer, so remove them separately.
