#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/../terraform/bootstrap"

export TF_VAR_app_name="${TF_VAR_app_name:-ping}"
export TF_VAR_github_repository="${TF_VAR_github_repository:-imkln@34764956/ping-as-a-service@1490637814}"
export TF_VAR_github_branch="${TF_VAR_github_branch:-main}"
export AWS_REGION="${AWS_REGION:-us-east-1}"

account=$(aws sts get-caller-identity --query Account --output text)
bucket="${TF_VAR_app_name}-terraform-state-$account"
existing=$(aws s3api list-buckets --query "Buckets[?Name=='$bucket'].Name" --output text)
if [[ -z $existing ]]; then
  aws s3 mb "s3://$bucket" --region "$AWS_REGION"
  aws s3api put-bucket-encryption --bucket "$bucket" --expected-bucket-owner "$account" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
fi

aws s3api put-public-access-block --bucket "$bucket" --expected-bucket-owner "$account" \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-versioning --bucket "$bucket" --expected-bucket-owner "$account" \
  --versioning-configuration Status=Enabled

issuer=token.actions.githubusercontent.com
provider=$(aws iam list-open-id-connect-providers --output text \
  --query "OpenIDConnectProviderList[?ends_with(Arn, ':oidc-provider/$issuer')].Arn")
if [[ -z $provider ]]; then
  aws iam create-open-id-connect-provider --url "https://$issuer" --client-id-list sts.amazonaws.com
fi

terraform init -backend-config="bucket=$bucket" -backend-config="allowed_account_ids=[\"$account\"]"
terraform apply
