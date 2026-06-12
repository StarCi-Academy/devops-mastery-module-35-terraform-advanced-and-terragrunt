# providers.tf (network layer) — pin providers, NO cloud credential needed.
# This layer uses only `random` + `local` providers so the whole lesson runs
# fully OFFLINE: state composition, blast radius and lock semantics are
# provider-agnostic concepts and need no AWS/GCP account to demonstrate.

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

  # Local backend on purpose: each layer keeps its OWN state file at a distinct
  # path => state isolation per layer, exactly like an S3 backend with a
  # per-layer `key`. The cloud (S3 + DynamoDB) variant lives in §2.1.5 Flow 5
  # as a require-creds branch; the mechanics here are identical.
  backend "local" {
    path = "network.tfstate"
  }
}
