mock_provider "oci" {
  mock_data "oci_identity_availability_domains" {
    defaults = {
      availability_domains = [
        { name = "AD-1", id = "ad1", compartment_id = "c" },
        { name = "AD-2", id = "ad2", compartment_id = "c" },
        { name = "AD-3", id = "ad3", compartment_id = "c" },
      ]
    }
  }

  mock_data "oci_core_images" {
    defaults = {
      images = [
        { id = "ocid1.image.oc1..test" },
      ]
    }
  }

  mock_data "oci_core_volume" {
    defaults = {
      availability_domain = "AD-1"
    }
  }
}

mock_provider "tailscale" {}

override_data {
  target = data.terraform_remote_state.network
  values = {
    outputs = {
      subnet_id = "ocid1.subnet.oc1..test"
      vcn_id    = "ocid1.vcn.oc1..test"
    }
  }
}

variables {
  region          = "us-ashburn-1"
  compartment_id  = "ocid1.compartment.oc1..test"
  state_namespace = "test"

  name                = "ash1"
  size                = { ocpus = 4, memory_gb = 24 }
  ts_auth_key         = "tskey-placeholder"
  subnet_id           = "ocid1.subnet.oc1..test"
  volume_id           = "ocid1.volume.oc1..test"
  generation          = 1
  ts_auth_key_invalid = false
}

run "stack_fresh_key_passes" {
  command = plan
}

run "new_instance_with_invalid_key_fails" {
  command = plan

  module {
    source = "../../modules/oci-node"
  }

  variables {
    ts_auth_key_invalid = true
  }

  expect_failures = [oci_core_instance.this]
}

run "first_boot" {
  command = apply

  module {
    source = "../../modules/oci-node"
  }

  assert {
    condition     = oci_core_instance.this.metadata["ts_auth_key_invalid"] == "false"
    error_message = "The instance should record that it launched with a valid key."
  }
}

run "existing_instance_with_invalid_key_passes" {
  command = plan

  module {
    source = "../../modules/oci-node"
  }

  variables {
    ts_auth_key_invalid = true
  }

  assert {
    condition     = oci_core_instance.this.metadata["ts_auth_key_invalid"] == "false"
    error_message = "ignore_changes should keep the launch-time value on an existing instance."
  }
}

run "resize_with_invalid_key_passes" {
  command = plan

  module {
    source = "../../modules/oci-node"
  }

  variables {
    size                = { ocpus = 2, memory_gb = 12 }
    ts_auth_key_invalid = true
  }

  assert {
    condition     = oci_core_instance.this.shape_config[0].ocpus == 2
    error_message = "An in-place update should not trip the guard."
  }
}

run "replace_with_invalid_key_fails" {
  command = plan

  module {
    source = "../../modules/oci-node"
  }

  variables {
    ts_auth_key_invalid = true
  }

  plan_options {
    replace = [oci_core_instance.this]
  }

  expect_failures = [oci_core_instance.this]
}

run "generation_bump_with_invalid_key_fails" {
  command = plan

  module {
    source = "../../modules/oci-node"
  }

  variables {
    generation          = 2
    ts_auth_key_invalid = true
  }

  expect_failures = [oci_core_instance.this]
}

run "replace_with_valid_key_passes" {
  command = plan

  module {
    source = "../../modules/oci-node"
  }

  plan_options {
    replace = [oci_core_instance.this]
  }

  assert {
    condition     = oci_core_instance.this.metadata["ts_auth_key_invalid"] == "false"
    error_message = "A replacement with a valid key should plan normally."
  }
}
