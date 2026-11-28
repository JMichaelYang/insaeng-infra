mock_provider "oci" {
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

override_module {
  target = module.bootstrap
  outputs = {
    user_data_base64 = "dGVzdA=="
  }
}

override_resource {
  target          = oci_core_instance.this
  override_during = plan
  values = {
    id     = "ocid1.instance.oc1.iad.test"
    region = "iad"
  }
}

variables {
  name           = "ash1"
  size           = { ocpus = 4, memory_gb = 24 }
  ts_auth_key    = "test"
  compartment_id = "ocid1.compartment.oc1..test"
  subnet_id      = "ocid1.subnet.oc1..test"
  volume_id      = "ocid1.volume.oc1..test"
  generation     = 1
}

run "stop_targets_the_instance" {
  command = plan

  assert {
    condition     = terraform_data.stop.input.instance_id == "ocid1.instance.oc1.iad.test"
    error_message = "The stop should target the node's instance."
  }

  assert {
    condition     = terraform_data.stop.input.region == "iad"
    error_message = "The stop should run in the instance's region."
  }

  assert {
    condition     = terraform_data.stop.triggers_replace == "ocid1.instance.oc1.iad.test"
    error_message = "The stop should be replaced with each new instance."
  }
}
