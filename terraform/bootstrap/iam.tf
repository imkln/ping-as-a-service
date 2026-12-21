data "aws_region" "current" {}

locals {
  account = data.aws_caller_identity.current.account_id
  region  = data.aws_region.current.region
  eks_arn = "arn:aws:eks:${local.region}:${local.account}"

  roles = {
    cluster = "arn:aws:iam::${local.account}:role/${var.app_name}-eks-cluster"
    workers = "arn:aws:iam::${local.account}:role/${var.app_name}-eks-workers"
    ebs_csi = "arn:aws:iam::${local.account}:role/${var.app_name}-eks-ebs-csi"
  }
}

resource "aws_iam_role_policy" "deploy" {
  name = "eks-infrastructure"
  role = aws_iam_role.github.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "eks:CreateCluster"
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:RequestedRegion"    = local.region
            "aws:RequestTag/Project" = var.app_name
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "eks:Describe*",
          "eks:List*",
          "eks:TagResource",
          "eks:UntagResource",
          "eks:UpdateCluster*",
          "eks:DeleteCluster",
          "eks:CreateAccessEntry",
          "eks:CreateNodegroup",
          "eks:UpdateNodegroup*",
          "eks:DeleteNodegroup",
          "eks:CreateAddon",
          "eks:UpdateAddon",
          "eks:DeleteAddon",
          "eks:CreatePodIdentityAssociation",
          "eks:UpdatePodIdentityAssociation",
          "eks:DeletePodIdentityAssociation"
        ]
        Resource = [
          "${local.eks_arn}:cluster/${var.app_name}",
          "${local.eks_arn}:nodegroup/${var.app_name}/*",
          "${local.eks_arn}:addon/${var.app_name}/*",
          "${local.eks_arn}:podidentityassociation/${var.app_name}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "eks:DescribeAddonVersions",
          "eks:DescribeClusterVersions",
          "ec2:Describe*",
        ]
        Resource  = "*"
        Condition = { StringEquals = { "aws:RequestedRegion" = local.region } }
      },
      {
        Effect = "Allow"
        Action = [
          "iam:CreateRole",
          "iam:GetRole",
          "iam:UpdateAssumeRolePolicy",
          "iam:PassRole",
          "iam:DeleteRole",
          "iam:ListRolePolicies",
          "iam:ListAttachedRolePolicies",
          "iam:ListInstanceProfilesForRole",
          "iam:ListRoleTags",
          "iam:TagRole",
        ]
        Resource = values(local.roles)
      },
      {
        Effect = "Allow"
        Action = [
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
        ]
        Resource = local.roles.cluster
        Condition = {
          ArnEquals = {
            "iam:PolicyARN" = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
        ]
        Resource = local.roles.workers
        Condition = {
          ArnEquals = {
            "iam:PolicyARN" = [
              "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
              "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly",
              "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
            ]
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
        ]
        Resource = local.roles.ebs_csi
        Condition = {
          ArnEquals = {
            "iam:PolicyARN" = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"
          }
        }
      },
      {
        Effect   = "Allow"
        Action   = "iam:PassRole"
        Resource = aws_iam_role.autoscaler.arn
        Condition = {
          StringEquals = { "iam:PassedToService" = "pods.eks.amazonaws.com" }
        }
      },
      {
        Effect = "Allow"
        Action = "iam:GetRole"
        Resource = [
          aws_iam_role.autoscaler.arn,
          "arn:aws:iam::${local.account}:role/aws-service-role/eks-nodegroup.amazonaws.com/AWSServiceRoleForAmazonEKSNodegroup"
        ]
      },
      {
        Effect   = "Allow"
        Action   = "iam:CreateServiceLinkedRole"
        Resource = "arn:aws:iam::${local.account}:role/aws-service-role/*"
        Condition = {
          StringEquals = { "iam:AWSServiceName" = ["eks.amazonaws.com", "eks-nodegroup.amazonaws.com"] }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "network" {
  name = "eks-network"
  role = aws_iam_role.github.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "ec2:CreateTags"
        Resource = "arn:aws:ec2:${local.region}:${local.account}:*"
        Condition = {
          StringEquals = {
            "ec2:CreateAction" = [
              "CreateVpc",
              "CreateSubnet",
              "CreateInternetGateway",
              "CreateRouteTable"
            ]
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:CreateVpc",
          "ec2:CreateSubnet",
          "ec2:CreateInternetGateway",
          "ec2:CreateRouteTable"
        ]
        Resource  = "arn:aws:ec2:${local.region}:${local.account}:*"
        Condition = { StringEquals = { "aws:RequestTag/Project" = var.app_name } }
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:ModifyVpcAttribute",
          "ec2:DeleteVpc",
          "ec2:CreateSubnet",
          "ec2:ModifySubnetAttribute",
          "ec2:DeleteSubnet",
          "ec2:AttachInternetGateway",
          "ec2:DetachInternetGateway",
          "ec2:DeleteInternetGateway",
          "ec2:CreateRouteTable",
          "ec2:AssociateRouteTable",
          "ec2:ReplaceRouteTableAssociation",
          "ec2:DisassociateRouteTable",
          "ec2:DeleteRouteTable",
          "ec2:CreateRoute",
          "ec2:ReplaceRoute",
          "ec2:DeleteRoute",
          "ec2:CreateTags",
          "ec2:DeleteTags",
        ]
        Resource  = "arn:aws:ec2:${local.region}:${local.account}:*"
        Condition = { StringEquals = { "aws:ResourceTag/Project" = var.app_name } }
      }
    ]
  })
}

resource "aws_iam_role" "autoscaler" {
  name = "${var.app_name}-eks-cluster-autoscaler"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-name"           = var.app_name
          "aws:RequestTag/kubernetes-namespace"       = "kube-system"
          "aws:RequestTag/kubernetes-service-account" = "cluster-autoscaler"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "autoscaler" {
  name = "scale-workers"
  role = aws_iam_role.autoscaler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "autoscaling:DescribeAutoScalingGroups",
          "autoscaling:DescribeAutoScalingInstances",
          "autoscaling:DescribeLaunchConfigurations",
          "autoscaling:DescribeScalingActivities",
          "autoscaling:DescribeTags",
          "ec2:DescribeImages",
          "ec2:DescribeInstanceTypes",
          "ec2:DescribeLaunchTemplateVersions",
          "ec2:GetInstanceTypesFromInstanceRequirements",
          "eks:DescribeNodegroup"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "autoscaling:SetDesiredCapacity",
          "autoscaling:TerminateInstanceInAutoScalingGroup"
        ]
        Resource = "arn:aws:autoscaling:${local.region}:${local.account}:autoScalingGroup:*:autoScalingGroupName/*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/k8s.io/cluster-autoscaler/enabled"         = "true"
            "aws:ResourceTag/k8s.io/cluster-autoscaler/${var.app_name}" = "owned"
          }
        }
      }
    ]
  })
}
