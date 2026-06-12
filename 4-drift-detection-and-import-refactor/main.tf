# main.tf — offline baseline. Every resource here is created by random/local
# providers, so the whole drift/import/moved/state lab runs with ZERO cloud
# credentials and ZERO billable resource.

# Stable, stateful identifier. random_pet computes its value ONCE on the first
# apply and stores it in terraform.tfstate; later applies reuse it. This is the
# "stateful" resource we refactor with moved {} and prove survives a rename.
resource "random_pet" "server" {
  length    = var.pet_length
  separator = "-"
}

# A managed file on disk. Editing this file OUTSIDE Terraform (e.g. echo >> it)
# is exactly an out-of-band change: the next `terraform plan` refreshes the
# local_file from disk, sees content != state, and reports drift. This is the
# offline analogue of someone editing a security group in the cloud Console.
resource "local_file" "config" {
  filename = "${path.module}/generated/app.conf"
  content  = "lesson=${var.lesson}\nserver=${random_pet.server.id}\nport=8080\n"
}
