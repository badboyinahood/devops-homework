data "aws_subnet" "database" {
  count = var.use_aurora && var.multi_az ? length(var.subnet_ids) : 0

  id = var.subnet_ids[count.index]
}

locals {
  database_availability_zones = sort(distinct([
    for subnet in data.aws_subnet.database : subnet.availability_zone
  ]))
}
