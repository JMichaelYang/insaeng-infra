locals {
  ci_workload_compartment = oci_identity_compartment.insaeng.name
  ci_state_compartment    = oci_identity_compartment.insaeng_state.name
  ci_state_bucket         = "target.bucket.name = '${oci_objectstorage_bucket.tfstate.name}'"

  ci_shared_conditions = [
    "request.principal.type = 'identityfederateddomainapp'",
  ]

  ci_plan_conditions = concat(local.ci_shared_conditions, [
    "request.principal.ext_repository_id = '1475167325'",
  ])

  ci_apply_conditions = concat(local.ci_shared_conditions, [
    "request.principal.name = 'repo:JMichaelYang@5275392/insaeng-infra@1475167325:environment:production'",
    "request.principal.ext_environment = 'production'",
    "request.principal.ext_ref = 'refs/heads/main'",
  ])

  ci_plan_where        = "where all { ${join(", ", local.ci_plan_conditions)} }"
  ci_plan_bucket_where = "where all { ${join(", ", concat(local.ci_plan_conditions, [local.ci_state_bucket]))} }"

  ci_apply_where        = "where all { ${join(", ", local.ci_apply_conditions)} }"
  ci_apply_bucket_where = "where all { ${join(", ", concat(local.ci_apply_conditions, [local.ci_state_bucket]))} }"

  ci_plan_statements = [
    "Allow any-user to read all-resources in compartment ${local.ci_workload_compartment} ${local.ci_plan_where}",
    "Allow any-user to read buckets in compartment ${local.ci_state_compartment} ${local.ci_plan_bucket_where}",
    "Allow any-user to read objects in compartment ${local.ci_state_compartment} ${local.ci_plan_bucket_where}",
  ]

  ci_apply_statements = [
    "Allow any-user to manage virtual-network-family in compartment ${local.ci_workload_compartment} ${local.ci_apply_where}",
    "Allow any-user to manage instance-family in compartment ${local.ci_workload_compartment} ${local.ci_apply_where}",
    "Allow any-user to manage volume-family in compartment ${local.ci_workload_compartment} ${local.ci_apply_where}",
    "Allow any-user to read all-resources in compartment ${local.ci_workload_compartment} ${local.ci_apply_where}",
    "Allow any-user to read buckets in compartment ${local.ci_state_compartment} ${local.ci_apply_bucket_where}",
    "Allow any-user to manage objects in compartment ${local.ci_state_compartment} ${local.ci_apply_bucket_where}",
  ]

  ci_manage_all_resources = [
    for statement in concat(local.ci_plan_statements, local.ci_apply_statements) : statement
    if can(regex("manage\\s+all-resources", lower(statement)))
  ]
}

resource "oci_identity_policy" "ci_plan" {
  compartment_id = var.tenancy_ocid
  name           = "insaeng-ci-plan"
  description    = "Lets insaeng-infra CI plan runs read the insaeng compartment and the CI state bucket."
  freeform_tags  = local.freeform_tags
  statements     = local.ci_plan_statements

  lifecycle {
    precondition {
      condition     = length(local.ci_manage_all_resources) == 0
      error_message = "CI policy statements must not grant manage all-resources."
    }
  }
}

resource "oci_identity_policy" "ci_apply" {
  compartment_id = var.tenancy_ocid
  name           = "insaeng-ci-apply"
  description    = "Lets insaeng-infra production CI on main manage network, compute and volumes and write the CI state bucket."
  freeform_tags  = local.freeform_tags
  statements     = local.ci_apply_statements

  lifecycle {
    precondition {
      condition     = length(local.ci_manage_all_resources) == 0
      error_message = "CI policy statements must not grant manage all-resources."
    }
  }
}
