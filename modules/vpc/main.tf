# VPC
resource "aws_vpc" "tenant_vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name = var.vpc_name
  }
}

# Public Subnets
resource "aws_subnet" "tenant_public_subnet" {
  for_each = var.tenant_public_subnet

  vpc_id            = aws_vpc.tenant_vpc.id
  cidr_block        = each.value.subnet_cidr_block
  availability_zone = each.value.az

  tags = merge(
    {
      Name                     = each.value.name
      tier                     = "public"
      "kubernetes.io/role/elb" = "1"
    },
    var.cluster_name != "" ? {
      "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    } : {}
  )
}

#private Subnets
resource "aws_subnet" "tenant_private_subnet" {
  for_each = var.tenant_private_subnet

  vpc_id            = aws_vpc.tenant_vpc.id
  cidr_block        = each.value.subnet_cidr_block
  availability_zone = each.value.az

  tags = merge(
    {
      Name                               = each.value.name
      tier                               = "private"
      "kubernetes.io/role/internal-elb" = "1"
    },
    var.cluster_name != "" ? {
      "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    } : {}
  )
}

#Internet Gateway
resource "aws_internet_gateway" "tenant_IGW" {
    vpc_id = aws_vpc.tenant_vpc.id

    tags = {
        Name = "${var.vpc_name}-igw"
    }
}

#EIP
resource "aws_eip" "tenant_nat_eip" {
  domain = "vpc"
  tags = {
    Name = "${var.vpc_name}-eip"
  }
  depends_on = [aws_internet_gateway.tenant_IGW]
}

#Nat Gateway
resource "aws_nat_gateway" "tenant_nat_gw" {
  allocation_id = aws_eip.tenant_nat_eip.id
  subnet_id     = aws_subnet.tenant_public_subnet["pub-a"].id

  tags = {
    Name = "${var.vpc_name}-nat-gw"
  }
  depends_on = [aws_internet_gateway.tenant_IGW]
}

# public Route table
resource "aws_route_table" "tenant_public_rt" {
  vpc_id = aws_vpc.tenant_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tenant_IGW.id
  }
  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

resource "aws_route_table" "tenant_private_rt" {
  vpc_id = aws_vpc.tenant_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.tenant_nat_gw.id
  }
  tags = {
    Name = "${var.vpc_name}-private-rt"
  }
}

# Public Subnet Route Table Associations
resource "aws_route_table_association" "tenant_public_subnet_assoc" {
  for_each = var.tenant_public_subnet

  subnet_id      = aws_subnet.tenant_public_subnet[each.key].id
  route_table_id = aws_route_table.tenant_public_rt.id
}

# Private Subnet Route Table Associations
resource "aws_route_table_association" "tenant_private_subnet_assoc" {
  for_each = var.tenant_private_subnet

  subnet_id      = aws_subnet.tenant_private_subnet[each.key].id
  route_table_id = aws_route_table.tenant_private_rt.id
}

