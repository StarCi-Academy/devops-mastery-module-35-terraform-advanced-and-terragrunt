# providers.tf (app layer) — UPPER layer. Same offline providers, its OWN state
# file (app.tfstate) at a path distinct from the network layer => state
# isolation. Changing this layer can never touch the network state.

terraform {
  required_version = ">= 1.5"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }

  backend "local" {
    path = "app.tfstate"
  }
}
