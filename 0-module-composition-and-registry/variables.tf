variable "lesson_slug" {
  type        = string
  description = "Lesson identifier woven into every artifact name and tag so resources are greppable."
  default     = "module-composition"
}

variable "environment" {
  type        = string
  description = "Environment label propagated to the public label module and the local child module."
  default     = "lab"
}
