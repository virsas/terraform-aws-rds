# Terraform AWS RDS Module

A Terraform module for managing [Amazon RDS](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/CHAP_AuroraOverview.html) database clusters. The module optionally creates a DB Subnet Group, a DB Cluster Parameter Group, an RDS (Aurora) cluster and a configurable number of cluster instances, with support for encryption at rest, automated backups, snapshot restores and CloudWatch Logs exports.

## Features

- **Independent Feature Toggles**: Each component (subnet group, parameter group, cluster) is created only when its own `*_create` flag is enabled, so existing resources can be reused.
- **DB Subnet Group**: Creates a DB Subnet Group from a list of subnet IDs and tags it with its own name.
- **Cluster Parameter Group**: Creates a DB Cluster Parameter Group and populates it from a map of parameters, each with an optional apply method.
- **Aurora Cluster**: Creates an RDS cluster with configurable engine, engine mode, engine version, database name, master credentials and port.
- **Encryption at Rest**: Enables storage encryption by default and accepts an optional customer managed KMS key.
- **Scaling & Read Replicas**: Creates an arbitrary number of cluster instances, each with an increasing promotion tier so the first instance is the preferred writer and the rest act as readers.
- **Backups & Maintenance**: Configures backup retention, preferred backup window, preferred maintenance window, minor version auto-upgrades and major version upgrades.
- **Snapshot Handling**: Supports restoring a cluster from an existing snapshot and controls whether a final snapshot is taken on deletion.
- **Deletion Protection**: Enables deletion protection by default to guard against accidental cluster removal.
- **IAM Integration**: Enables IAM database authentication by default and can associate IAM roles with the cluster.
- **Log Exports**: Exports selected database log types to CloudWatch Logs.

---

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.0, < 7.0 |

---

## Usage Examples

### Basic Example

Create a DB Subnet Group, a Cluster Parameter Group and a single instance Aurora PostgreSQL cluster. The master password is read from AWS Secrets Manager rather than being hardcoded:

```hcl
data "aws_secretsmanager_secret_version" "rds" {
  secret_id = "vss/rds/api/master"
}

module "rds" {
  source = "git::https://github.com/virsas/terraform-aws-rds.git?ref=v3.0"

  subnet_create  = true
  subnet_name    = "vss-api-subnet-group"
  subnet_subnets = ["subnet-0a1b2c3d4e5f60718", "subnet-0a1b2c3d4e5f60719"]

  params_create = true
  params_name   = "vss-api-params"

  rds_create        = true
  rds_identifier    = "vss-api"
  rds_database      = "api"
  rds_user          = "apiadmin"
  rds_pass          = data.aws_secretsmanager_secret_version.rds.secret_string
  rds_subnet_id     = "vss-api-subnet-group"
  rds_parameters_id = "vss-api-params"
  rds_sec_groups    = ["sg-0a1b2c3d4e5f60718"]
}
```

> [!NOTE]
> `rds_pass` is a sensitive input. Always source it from AWS Secrets Manager, SSM Parameter Store or another secret store, never from a plaintext literal committed to version control.

### Advanced Example (Multi-Instance, KMS Encryption & Log Exports)

Create a highly available Aurora PostgreSQL cluster with three instances (one writer and two readers), a customer managed KMS key, custom cluster parameters, a longer backup retention and PostgreSQL log exports to CloudWatch Logs:

```hcl
module "rds_production" {
  source = "git::https://github.com/virsas/terraform-aws-rds.git?ref=v3.0"

  subnet_create  = true
  subnet_name    = "vss-prod-subnet-group"
  subnet_subnets = [
    "subnet-0a1b2c3d4e5f60718",
    "subnet-0a1b2c3d4e5f60719",
    "subnet-0a1b2c3d4e5f6071a"
  ]

  params_create = true
  params_name   = "vss-prod-params"
  params_family = "aurora-postgresql15"
  params_parameters = {
    max_connections = {
      name         = "max_connections"
      value        = "8192"
      apply_method = "pending-reboot"
    }
    log_min_duration_statement = {
      name         = "log_min_duration_statement"
      value        = "500"
      apply_method = "immediate"
    }
  }

  rds_create         = true
  rds_identifier     = "vss-prod"
  rds_engine         = "aurora-postgresql"
  rds_engine_mode    = "provisioned"
  rds_engine_version = "15.4"
  rds_database       = "production"
  rds_user           = "prodadmin"
  rds_pass           = var.rds_master_password
  rds_port           = 5432

  rds_encrypted = true
  rds_kms_id    = "arn:aws:kms:eu-west-1:123456789012:key/12345678-1234-1234-1234-123456789012"

  rds_sec_groups    = ["sg-0a1b2c3d4e5f60718"]
  rds_subnet_id     = "vss-prod-subnet-group"
  rds_parameters_id = "vss-prod-params"

  rds_count    = 3
  rds_instance = "db.r6g.large"

  rds_backup_period      = 30
  rds_backup_window      = "02:00-02:30"
  rds_maintenance_window = "sun:03:00-sun:04:00"

  rds_deletion_protection = true
  rds_copy_tags_to_snapshot = true
  rds_iam_database_authentication_enabled = true

  rds_cw_logs = ["postgresql"]

  rds_iam_roles = [
    "arn:aws:iam::123456789012:role/vss-rds-s3-import"
  ]
}
```

### Aurora MySQL Example

Run the module against the Aurora MySQL engine. Note that the engine, engine version, parameter group family, port and exported log types all have to be changed together:

```hcl
module "rds_mysql" {
  source = "git::https://github.com/virsas/terraform-aws-rds.git?ref=v3.0"

  subnet_create  = true
  subnet_name    = "vss-mysql-subnet-group"
  subnet_subnets = ["subnet-0a1b2c3d4e5f60718", "subnet-0a1b2c3d4e5f60719"]

  params_create = true
  params_name   = "vss-mysql-params"
  params_family = "aurora-mysql8.0"
  params_parameters = {
    max_connections = {
      name         = "max_connections"
      value        = "4096"
      apply_method = "pending-reboot"
    }
  }

  rds_create         = true
  rds_identifier     = "vss-mysql"
  rds_engine         = "aurora-mysql"
  rds_engine_version = "8.0.mysql_aurora.3.05.2"
  rds_database       = "shop"
  rds_user           = "shopadmin"
  rds_pass           = var.rds_master_password
  rds_port           = 3306

  rds_subnet_id     = "vss-mysql-subnet-group"
  rds_parameters_id = "vss-mysql-params"
  rds_sec_groups    = ["sg-0a1b2c3d4e5f60718"]

  rds_count    = 2
  rds_instance = "db.t4g.medium"

  rds_cw_logs = ["audit", "error", "general", "slowquery"]
}
```

### Snapshot Restore Example (Reusing Existing Groups)

Restore a short lived development cluster from an existing snapshot, reusing a subnet group and parameter group that are managed elsewhere. Deletion protection and the final snapshot are both disabled so the cluster can be torn down easily:

```hcl
module "rds_restore" {
  source = "git::https://github.com/virsas/terraform-aws-rds.git?ref=v3.0"

  subnet_create = false
  params_create = false

  rds_create        = true
  rds_identifier    = "vss-dev-restore"
  rds_database      = "api"
  rds_user          = "apiadmin"
  rds_pass          = var.rds_master_password
  rds_subnet_id     = "vss-shared-subnet-group"
  rds_parameters_id = "vss-shared-params"
  rds_sec_groups    = ["sg-0a1b2c3d4e5f60718"]

  rds_snapshot_identifier = "arn:aws:rds:eu-west-1:123456789012:cluster-snapshot:vss-api-2026-09-01"

  rds_count    = 1
  rds_instance = "db.t4g.medium"
  rds_public   = false

  rds_apply_immediately   = true
  rds_deletion_protection = false
  rds_skip_final_snapshot = true
  rds_major_upgrade       = true
}
```

---

## Resources

| Name | Type |
|------|------|
| [aws_db_subnet_group.vss](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group) | resource |
| [aws_rds_cluster.vss](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster) | resource |
| [aws_rds_cluster_instance.vss](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster_instance) | resource |
| [aws_rds_cluster_parameter_group.vss](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster_parameter_group) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_subnet_create"></a> [subnet\_create](#input\_subnet\_create) | Whether to create the DB Subnet Group. | `bool` | `false` | no |
| <a name="input_subnet_name"></a> [subnet\_name](#input\_subnet\_name) | The name of the DB Subnet Group. Must be a unique identifier and is required when `subnet_create` is `true`. | `string` | `""` | no |
| <a name="input_subnet_subnets"></a> [subnet\_subnets](#input\_subnet\_subnets) | List of subnet IDs to include in the DB Subnet Group. | `list(string)` | `[]` | no |
| <a name="input_params_create"></a> [params\_create](#input\_params\_create) | Whether to create the RDS Cluster Parameter Group. | `bool` | `false` | no |
| <a name="input_params_name"></a> [params\_name](#input\_params\_name) | The name of the RDS Cluster Parameter Group. Must be a unique identifier and is required when `params_create` is `true`. | `string` | `""` | no |
| <a name="input_params_family"></a> [params\_family](#input\_params\_family) | The family of the RDS Cluster Parameter Group, which must match the database engine in use (e.g. `aurora-postgresql15` or `aurora-mysql8.0`). | `string` | `"aurora-postgresql12"` | no |
| <a name="input_params_parameters"></a> [params\_parameters](#input\_params\_parameters) | Map of parameters to set in the parameter group. Each value holds the parameter `name`, its `value` and an optional `apply_method` of either `immediate` or `pending-reboot`. | <pre>map(object({<br>  name         = string<br>  value        = string<br>  apply_method = optional(string, "pending-reboot")<br>}))</pre> | <pre>{<br>  max_connections = {<br>    name         = "max_connections"<br>    value        = "4096"<br>    apply_method = "pending-reboot"<br>  }<br>}</pre> | no |
| <a name="input_rds_create"></a> [rds\_create](#input\_rds\_create) | Whether to create the RDS Cluster and its cluster instances. | `bool` | `false` | no |
| <a name="input_rds_identifier"></a> [rds\_identifier](#input\_rds\_identifier) | The cluster identifier of the RDS Cluster, also used as the prefix for instance identifiers. Required when `rds_create` is `true`. | `string` | `""` | no |
| <a name="input_rds_engine"></a> [rds\_engine](#input\_rds\_engine) | The database engine to use for the RDS Cluster (e.g. `aurora-postgresql` or `aurora-mysql`). | `string` | `"aurora-postgresql"` | no |
| <a name="input_rds_engine_mode"></a> [rds\_engine\_mode](#input\_rds\_engine\_mode) | The engine mode of the RDS Cluster. Valid values are `provisioned`, `serverless`, `parallelquery` and `global`. | `string` | `"provisioned"` | no |
| <a name="input_rds_engine_version"></a> [rds\_engine\_version](#input\_rds\_engine\_version) | The version number of the database engine to use. | `string` | `"12.16"` | no |
| <a name="input_rds_encrypted"></a> [rds\_encrypted](#input\_rds\_encrypted) | Whether the DB cluster storage should be encrypted at rest. | `bool` | `true` | no |
| <a name="input_rds_kms_id"></a> [rds\_kms\_id](#input\_rds\_kms\_id) | The KMS key identifier or ARN used to encrypt the DB cluster. Defaults to `null`, which uses the default RDS key. | `string` | `null` | no |
| <a name="input_rds_database"></a> [rds\_database](#input\_rds\_database) | The name of the database to create in the DB cluster. Required when `rds_create` is `true`. | `string` | `""` | no |
| <a name="input_rds_user"></a> [rds\_user](#input\_rds\_user) | The master username for the DB cluster. Required when `rds_create` is `true`. | `string` | `""` | no |
| <a name="input_rds_pass"></a> [rds\_pass](#input\_rds\_pass) | The master password for the DB cluster. Marked sensitive and required when `rds_create` is `true`. | `string` | `""` | no |
| <a name="input_rds_port"></a> [rds\_port](#input\_rds\_port) | The port number the DB cluster uses for connections. | `number` | `5432` | no |
| <a name="input_rds_sec_groups"></a> [rds\_sec\_groups](#input\_rds\_sec\_groups) | List of VPC security group IDs to associate with the DB cluster. | `list(string)` | `[]` | no |
| <a name="input_rds_subnet_id"></a> [rds\_subnet\_id](#input\_rds\_subnet\_id) | The name of the DB Subnet Group to use for the DB cluster and its instances. Required when `rds_create` is `true`. | `string` | `""` | no |
| <a name="input_rds_parameters_id"></a> [rds\_parameters\_id](#input\_rds\_parameters\_id) | The name of the DB Cluster Parameter Group to use for the DB cluster. Defaults to `null`, which uses the default parameter group for the engine. | `string` | `null` | no |
| <a name="input_rds_final_snapshot_identifier"></a> [rds\_final\_snapshot\_identifier](#input\_rds\_final\_snapshot\_identifier) | The name of the final DB snapshot taken when the DB cluster is deleted. | `string` | `"final"` | no |
| <a name="input_rds_skip_final_snapshot"></a> [rds\_skip\_final\_snapshot](#input\_rds\_skip\_final\_snapshot) | Whether to skip the final DB snapshot before the DB cluster is deleted. When `false`, a snapshot is created on deletion. | `bool` | `false` | no |
| <a name="input_rds_deletion_protection"></a> [rds\_deletion\_protection](#input\_rds\_deletion\_protection) | Whether deletion protection is enabled on the DB cluster. | `bool` | `true` | no |
| <a name="input_rds_backup_period"></a> [rds\_backup\_period](#input\_rds\_backup\_period) | The number of days for which automated backups are retained. | `number` | `7` | no |
| <a name="input_rds_backup_window"></a> [rds\_backup\_window](#input\_rds\_backup\_window) | The daily UTC time range during which automated backups are created (e.g. `04:00-04:30`). | `string` | `"04:00-04:30"` | no |
| <a name="input_rds_maintenance_window"></a> [rds\_maintenance\_window](#input\_rds\_maintenance\_window) | The weekly UTC time range during which system maintenance can occur (e.g. `mon:05:00-mon:05:30`). | `string` | `"mon:05:00-mon:05:30"` | no |
| <a name="input_rds_snapshot_identifier"></a> [rds\_snapshot\_identifier](#input\_rds\_snapshot\_identifier) | Name or ARN of the DB cluster snapshot, or ARN of the DB snapshot, to restore the cluster from. Defaults to `null`, which creates an empty cluster. | `string` | `null` | no |
| <a name="input_rds_apply_immediately"></a> [rds\_apply\_immediately](#input\_rds\_apply\_immediately) | Whether cluster and instance modifications are applied immediately instead of during the next maintenance window. | `bool` | `false` | no |
| <a name="input_rds_iam_database_authentication_enabled"></a> [rds\_iam\_database\_authentication\_enabled](#input\_rds\_iam\_database\_authentication\_enabled) | Whether mapping of AWS IAM accounts to database accounts is enabled. | `bool` | `true` | no |
| <a name="input_rds_copy_tags_to_snapshot"></a> [rds\_copy\_tags\_to\_snapshot](#input\_rds\_copy\_tags\_to\_snapshot) | Whether to copy all user-defined tags from the DB cluster to its snapshots. | `bool` | `true` | no |
| <a name="input_rds_iam_roles"></a> [rds\_iam\_roles](#input\_rds\_iam\_roles) | List of IAM role ARNs to associate with the DB cluster. | `list(string)` | `[]` | no |
| <a name="input_rds_cw_logs"></a> [rds\_cw\_logs](#input\_rds\_cw\_logs) | List of log types to export to CloudWatch Logs. Valid values depend on the engine: `postgresql` for Aurora PostgreSQL, and `audit`, `error`, `general` and `slowquery` for Aurora MySQL. | `list(string)` | `["postgresql"]` | no |
| <a name="input_rds_count"></a> [rds\_count](#input\_rds\_count) | Number of cluster instances to create. The first instance gets promotion tier 1 and acts as the writer, while the rest act as readers. | `number` | `1` | no |
| <a name="input_rds_instance"></a> [rds\_instance](#input\_rds\_instance) | Instance class to use for the RDS Cluster Instances (e.g. `db.t4g.medium`). | `string` | `"db.t4g.medium"` | no |
| <a name="input_rds_public"></a> [rds\_public](#input\_rds\_public) | Whether the DB instances should be publicly accessible. | `bool` | `false` | no |
| <a name="input_rds_maintenance"></a> [rds\_maintenance](#input\_rds\_maintenance) | Whether minor engine upgrades are applied automatically to the DB instances during the maintenance window. | `bool` | `true` | no |
| <a name="input_rds_major_upgrade"></a> [rds\_major\_upgrade](#input\_rds\_major\_upgrade) | Whether major version upgrades are allowed on the DB cluster. | `bool` | `false` | no |

---

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_subnet_id"></a> [subnet\_id](#output\_subnet\_id) | The ID of the DB Subnet Group, or an empty string when it is not created. |
| <a name="output_subnet_arn"></a> [subnet\_arn](#output\_subnet\_arn) | The ARN of the DB Subnet Group, or an empty string when it is not created. |
| <a name="output_subnet_supported_network_types"></a> [subnet\_supported\_network\_types](#output\_subnet\_supported\_network\_types) | The network types supported by the DB Subnet Group. |
| <a name="output_params_id"></a> [params\_id](#output\_params\_id) | The ID of the RDS Cluster Parameter Group, or an empty string when it is not created. |
| <a name="output_params_arn"></a> [params\_arn](#output\_params\_arn) | The ARN of the RDS Cluster Parameter Group, or an empty string when it is not created. |
| <a name="output_rds_arn"></a> [rds\_arn](#output\_rds\_arn) | The ARN of the RDS Cluster. |
| <a name="output_rds_id"></a> [rds\_id](#output\_rds\_id) | The ID of the RDS Cluster. |
| <a name="output_rds_cluster_identifier"></a> [rds\_cluster\_identifier](#output\_rds\_cluster\_identifier) | The cluster identifier of the RDS Cluster. |
| <a name="output_rds_cluster_resource_id"></a> [rds\_cluster\_resource\_id](#output\_rds\_cluster\_resource\_id) | The immutable resource ID of the RDS Cluster, used in IAM database authentication policies. |
| <a name="output_rds_cluster_members"></a> [rds\_cluster\_members](#output\_rds\_cluster\_members) | List of instance identifiers that are members of the RDS Cluster. |
| <a name="output_rds_availability_zones"></a> [rds\_availability\_zones](#output\_rds\_availability\_zones) | The availability zones in which the RDS Cluster instances can be created. |
| <a name="output_rds_engine"></a> [rds\_engine](#output\_rds\_engine) | The database engine of the RDS Cluster. |
| <a name="output_rds_engine_version_actual"></a> [rds\_engine\_version\_actual](#output\_rds\_engine\_version\_actual) | The running version of the database engine. |
| <a name="output_rds_endpoint"></a> [rds\_endpoint](#output\_rds\_endpoint) | The writer endpoint of the RDS Cluster. |
| <a name="output_rds_reader_endpoint"></a> [rds\_reader\_endpoint](#output\_rds\_reader\_endpoint) | The read-only endpoint of the RDS Cluster, load balanced across the reader instances. |
| <a name="output_rds_database_name"></a> [rds\_database\_name](#output\_rds\_database\_name) | The name of the database created in the RDS Cluster. |
| <a name="output_rds_port"></a> [rds\_port](#output\_rds\_port) | The port on which the RDS Cluster accepts connections. |
| <a name="output_rds_storage_encrypted"></a> [rds\_storage\_encrypted](#output\_rds\_storage\_encrypted) | Whether the RDS Cluster storage is encrypted at rest. |
| <a name="output_rds_hosted_zone_id"></a> [rds\_hosted\_zone\_id](#output\_rds\_hosted\_zone\_id) | The Route53 hosted zone ID of the RDS Cluster endpoint. |
| <a name="output_rds_replication_source_identifier"></a> [rds\_replication\_source\_identifier](#output\_rds\_replication\_source\_identifier) | The ARN of the source DB cluster if this cluster is a read replica. |

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
