locals {
  oci_state       = data.terraform_remote_state.foundation_oci.outputs
  tailscale_state = data.terraform_remote_state.foundation_tailscale.outputs

  actions_variables = {
    OCI_TENANCY_OCID   = var.tenancy_ocid
    OCI_REGION         = var.region
    OCI_DOMAIN_URL     = replace(local.oci_state.ci_domain_url, ":443", "")
    TS_PLAN_CLIENT_ID  = local.tailscale_state.plan_identity_id
    TS_PLAN_AUDIENCE   = local.tailscale_state.plan_audience
    TS_APPLY_CLIENT_ID = local.tailscale_state.apply_identity_id
    TS_APPLY_AUDIENCE  = local.tailscale_state.apply_audience
  }
}

resource "github_actions_variable" "ci" {
  for_each = local.actions_variables

  repository    = local.repository
  variable_name = each.key
  value         = each.value
}

resource "github_actions_secret" "oci_oidc_client" {
  repository      = local.repository
  secret_name     = "OCI_OIDC_CLIENT"
  plaintext_value = "${local.oci_state.ci_client_id}:${local.oci_state.ci_client_secret}"
}

resource "github_actions_secret" "porkbun_api_key" {
  repository      = local.repository
  secret_name     = "PORKBUN_API_KEY"
  plaintext_value = var.porkbun_api_key
}

resource "github_actions_secret" "porkbun_secret_api_key" {
  repository      = local.repository
  secret_name     = "PORKBUN_SECRET_API_KEY"
  plaintext_value = var.porkbun_secret_api_key
}
