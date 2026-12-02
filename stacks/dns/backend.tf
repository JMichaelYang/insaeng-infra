terraform {
  backend "oci" {
    key = "dns/terraform.tfstate"
  }
}
