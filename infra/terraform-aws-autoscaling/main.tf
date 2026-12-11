### Provider definition

provider "aws" {
  region = var.aws_region
}

### Module Main

# Retrouve le VPC et ses sous-réseaux grâce à leurs noms
module "discovery" {
  source        = "github.com/Lowess/terraform-aws-discovery"
  aws_region    = var.aws_region
  vpc_name      = var.vpc_name
  ec2_ami_names = ["restaurant-landingpage-v1.1.0"]
}
