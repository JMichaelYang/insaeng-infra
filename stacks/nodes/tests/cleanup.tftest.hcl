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

override_resource {
  target          = module.node["ash1"].oci_core_instance.this
  override_during = plan
  values = {
    id = "ocid1.instance.oc1..ash1"
  }
}

variables {
  region          = "us-ashburn-1"
  compartment_id  = "ocid1.compartment.oc1..test"
  state_namespace = "test"
}

run "cleanup_per_default_node" {
  command = plan

  assert {
    condition     = keys(terraform_data.device_cleanup) == ["ash1"]
    error_message = "There should be one device cleanup per node."
  }

  assert {
    condition     = terraform_data.device_cleanup["ash1"].input == { hostname = "ash1", tag = "tag:server" }
    error_message = "The ash1 cleanup should carry its tailnet hostname and tag:server in input."
  }

  assert {
    condition     = terraform_data.device_cleanup["ash1"].input.hostname == module.node["ash1"].hostname
    error_message = "The cleanup hostname should be the hostname the node registers with."
  }

  assert {
    condition     = terraform_data.device_cleanup["ash1"].triggers_replace == [5, "ocid1.instance.oc1..ash1"]
    error_message = "The ash1 cleanup should be replaced with its generation and its instance."
  }
}

run "cleanup_follows_node_name_and_generation" {
  command = plan

  variables {
    nodes = {
      iad1 = { ocpus = 2, memory_gb = 12, volume = "iad1-data", generation = 7 }
    }
    volumes = {
      "iad1-data" = { size_gb = 50, ad = 2 }
    }
  }

  assert {
    condition     = keys(terraform_data.device_cleanup) == ["iad1"]
    error_message = "The cleanup should be keyed by node name."
  }

  assert {
    condition     = terraform_data.device_cleanup["iad1"].input.hostname == "iad1"
    error_message = "The iad1 cleanup should match the iad1 device."
  }

  assert {
    condition     = terraform_data.device_cleanup["iad1"].triggers_replace[0] == 7
    error_message = "The iad1 cleanup should be replaced when the iad1 generation changes."
  }
}

run "no_nodes_no_cleanup" {
  command = plan

  variables {
    nodes = {}
  }

  assert {
    condition     = length(terraform_data.device_cleanup) == 0
    error_message = "No nodes should mean no device cleanups."
  }
}
