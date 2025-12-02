variable "domain_name" { type = string }
variable "alternative_names" { 
  type = list(string)
  default = [] 
}
variable "project_prefix" { type = string }

