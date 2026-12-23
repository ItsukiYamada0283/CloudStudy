variable "environment" {
  description = "研修資料の利用環境を示すタグの値"
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment には dev または prod を指定してください。"
  }
}
