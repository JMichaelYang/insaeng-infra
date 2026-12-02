data "terraform_remote_state" "nodes" {
  backend = "oci"

  config = {
    bucket              = "insaeng-tfstate"
    namespace           = var.state_namespace
    region              = var.region
    key                 = "nodes/terraform.tfstate"
    auth                = var.oci_auth
    config_file_profile = var.oci_auth == "SecurityToken" ? var.oci_profile : null
  }
}
