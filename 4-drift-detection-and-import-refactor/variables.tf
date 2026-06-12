# variables.tf — knobs for the offline lab.
variable "lesson" {
  description = "Lesson slug, stamped into resource content so a tag/label sweep can find leftovers."
  type        = string
  default     = "4-drift-detection-and-import-refactor"
}

variable "pet_length" {
  description = "Word count for the random_pet name used as a stable, stateful identifier."
  type        = number
  default     = 2
}
