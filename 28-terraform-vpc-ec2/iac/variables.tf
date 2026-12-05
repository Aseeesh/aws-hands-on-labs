variable "region" {
  type    = string
  default = "ap-southeast-2"
}

variable "allowed_cidr" {
  description = "The one public IPv4 address allowed to reach the web server, written as a /32."
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_cidr, 0)) && endswith(var.allowed_cidr, "/32")
    error_message = "allowed_cidr must be a single IPv4 address ending in /32."
  }
}
