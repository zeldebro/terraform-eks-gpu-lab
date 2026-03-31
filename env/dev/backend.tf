# ─── Remote Backend: S3 + DynamoDB State Locking ────────────────────────────────
# Stores Terraform state in S3 and uses DynamoDB for locking to prevent
# concurrent modifications. Create the bucket and table before first init:
#
#   aws s3api create-bucket --bucket <your-bucket> --region us-east-1
#   aws s3api put-bucket-versioning --bucket <your-bucket> --versioning-configuration Status=Enabled
#   aws dynamodb create-table \
#     --table-name terraform-lock \
#     --attribute-definitions AttributeName=LockID,AttributeType=S \
#     --key-schema AttributeName=LockID,KeyType=HASH \
#     --billing-mode PAY_PER_REQUEST
#
# Then uncomment the backend block below and run: terraform init -migrate-state

# terraform {
#   backend "s3" {
#     bucket         = "nvidia-cert-lab-tfstate"
#     key            = "env/dev/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-lock"
#     encrypt        = true
#   }
# }

