# --- DB Subnet Group Variables ---

variable "subnet_create" {
  description = "Whether to create the DB Subnet Group. Defaults to false."
  type        = bool
  default     = false
}

variable "subnet_name" {
  description = "The name of the DB Subnet Group. This should be a unique identifier for your subnet group."
  type        = string
  default     = ""
  validation {
    condition     = var.subnet_create == false || (var.subnet_create == true && length(var.subnet_name) > 0)
    error_message = "The 'subnet_name' variable is required when 'subnet_create' is set to true."
  }
}

variable "subnet_subnets" {
  description = "A list of subnet IDs to include in the DB Subnet Group."
  type        = list(string)
  default     = []
}


# --- RDS Cluster Parameter Group Variables ---

variable "params_create" {
  description = "Whether to create the RDS Cluster Parameter Group. Defaults to false."
  type        = bool
  default     = false
}

variable "params_name" {
  description = "The name of the RDS Cluster Parameter Group. This should be a unique identifier for your parameter group."
  type        = string
  default     = ""
  validation {
    condition     = var.params_create == false || (var.params_create == true && length(var.params_name) > 0)
    error_message = "The 'params_name' variable is required when 'params_create' is set to true."
  }
}

variable "params_family" {
  description = "The family of the RDS Cluster Parameter Group. This should match the database engine you are using (e.g., 'aurora-postgresql12 which is the default value')."
  type        = string
  default     = "aurora-postgresql12"
}

variable "params_parameters" {
  description = <<EOD
A map of parameters to set in the parameter group. Each key should be the parameter name, and each value should be a map with the following keys:
  - name: The name of the parameter.
  - value: The value of the parameter.
  - apply_method (optional): The apply method for the parameter. Valid values are 'immediate' or 'pending-reboot'. Defaults to 'pending-reboot'.
EOD
  type = map(object({
    name         = string
    value        = string
    apply_method = optional(string, "pending-reboot")
  }))
  default = {
    max_connections = {
      name         = "max_connections"
      value        = "4096"
      apply_method = "pending-reboot"
    }
  }
}


# --- RDS Cluster Variables ---

variable "rds_create" {
  description = "Whether to create the RDS Cluster. Defaults to false."
  type        = bool
  default     = false
}

variable "rds_identifier" {
  description = "The identifier of the RDS Cluster. This should be a unique identifier for your cluster."
  type        = string
  default     = ""
  validation {
    condition     = var.rds_create == false || (var.rds_create == true && length(var.rds_identifier) > 0)
    error_message = "The 'rds_identifier' variable is required when 'rds_create' is set to true."
  }
}

variable "rds_engine" {
  description = "The database engine to use for the RDS Cluster (e.g., 'aurora-postgresql')."
  type        = string
  default     = "aurora-postgresql"
}

variable "rds_engine_mode" {
  description = "The engine mode of the RDS Cluster. Valid values are 'provisioned', 'serverless', 'parallelquery', 'global'. Defaults to 'provisioned'."
  type        = string
  default     = "provisioned"
}

variable "rds_engine_version" {
  description = "The version number of the database engine to use."
  type        = string
  default     = "12.16"
}

variable "rds_encrypted" {
  description = "Indicates whether the DB cluster should be encrypted. Defaults to true."
  type        = bool
  default     = true
}

variable "rds_kms_id" {
  description = "The KMS key identifier to use when encrypting the DB cluster."
  type        = string
  default     = null
}

variable "rds_database" {
  description = "The name of the database to create in the DB cluster."
  type        = string
  default     = ""
  validation {
    condition     = var.rds_create == false || (var.rds_create == true && length(var.rds_database) > 0)
    error_message = "The 'rds_database' variable is required when 'rds_create' is set to true."
  }
}

variable "rds_user" {
  description = "The master username for the DB cluster."
  type        = string
  default     = ""
  validation {
    condition     = var.rds_create == false || (var.rds_create == true && length(var.rds_user) > 0)
    error_message = "The 'rds_user' variable is required when 'rds_create' is set to true."
  }
}

variable "rds_pass" {
  description = "The master password for the DB cluster."
  type        = string
  sensitive   = true
  default     = ""
  validation {
    condition     = var.rds_create == false || (var.rds_create == true && length(var.rds_pass) > 0)
    error_message = "The 'rds_pass' variable is required when 'rds_create' is set to true."
  }
}

variable "rds_port" {
  description = "The port number the DB cluster uses for connections. Defaults to 5432."
  type        = number
  default     = 5432
}

variable "rds_sec_groups" {
  description = "A list of VPC security group IDs to associate with the DB cluster."
  type        = list(string)
  default     = []
}

variable "rds_subnet_id" {
  description = "The name of the DB Subnet Group to use for the DB cluster."
  type        = string
  default     = ""
  validation {
    condition     = var.rds_create == false || (var.rds_create == true && length(var.rds_subnet_id) > 0)
    error_message = "The 'rds_subnet_id' variable is required when 'rds_create' is set to true."
  }
}

variable "rds_parameters_id" {
  description = "The name of the DB Cluster Parameter Group to use for the DB cluster."
  type        = string
  default     = null
}

variable "rds_final_snapshot_identifier" {
  description = "The name of your final DB snapshot when this DB cluster is deleted. If specified, no DBSnapshot is created when this DB cluster is deleted."
  type        = string
  default     = "final"
}

variable "rds_skip_final_snapshot" {
  description = "Determines whether a final DB snapshot is created before the DB cluster is deleted. If true is specified, no DBSnapshot is created when this DB cluster is deleted. If false is specified, a DB snapshot is created before the DB cluster is deleted."
  type        = bool
  default     = false
}

variable "rds_deletion_protection" {
  description = "Indicates whether deletion protection is enabled. Defaults to true."
  type        = bool
  default     = true
}

variable "rds_backup_period" {
  description = "The number of days for which automated backups are retained. Defaults to 7."
  type        = number
  default     = 7
}

variable "rds_backup_window" {
  description = "The daily time range during which automated backups are created if automated backups are enabled."
  type        = string
  default     = "04:00-04:30"
}

variable "rds_maintenance_window" {
  description = "The weekly time range during which system maintenance can occur."
  type        = string
  default     = "mon:05:00-mon:05:30"
}

variable "rds_snapshot_identifier" {
  description = "Specifies whether or not the DB cluster is created from a snapshot. You can use either the name or ARN when specifying a DB cluster snapshot, or the ARN when specifying a DB snapshot."
  type        = string
  default     = null
}

variable "rds_apply_immediately" {
  description = "Specifies whether any cluster modifications are applied immediately, or during the next maintenance window. Defaults to false."
  type        = bool
  default     = false
}

variable "rds_iam_database_authentication_enabled" {
  description = "Specifies whether or mappings of AWS Identity and Access Management (IAM) accounts to database accounts is enabled. Defaults to true."
  type        = bool
  default     = true
}

variable "rds_copy_tags_to_snapshot" {
  description = "Indicates whether to copy all of the user-defined tags from the DB cluster to snapshots of the DB cluster. Defaults to true."
  type        = bool
  default     = true
}

variable "rds_iam_roles" {
  description = "A list of IAM role ARNs that can be used to access the DB cluster."
  type        = list(string)
  default     = []
}

variable "rds_cw_logs" {
  description = "A list of log types that need to be enabled for exporting to CloudWatch Logs. Valid values are: 'audit', 'error', 'general', 'slowquery'."
  type        = list(string)
  default     = ["postgresql"]
}

variable "rds_count" {
  description = "Number of RDS instances to create. Defaults to 1."
  type        = number
  default     = 1
}

variable "rds_instance" {
  description = "Instance class to use for the RDS Cluster Instances (e.g., 'db.t3.medium')."
  type        = string
  default     = "db.t4g.medium"
}

variable "rds_public" {
  description = "Indicates whether the DB instances should be publicly accessible. Defaults to false."
  type        = bool
  default     = false
}

variable "rds_maintenance" {
  description = "Indicates whether minor engine upgrades should be applied automatically to the DB instance during the maintenance window. Defaults to true."
  type        = bool
  default     = true
}

variable "rds_major_upgrade" {
  description = "Indicates that major version upgrades are allowed. Defaults to false."
  type        = bool
  default     = false
}