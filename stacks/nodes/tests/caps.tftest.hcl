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
}

run "within_caps" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 24, boot_gb = 50, volume = "ash1-data", generation = 1 }
    }
    volumes = {
      "ash1-data" = { size_gb = 150, ad = 1 }
    }
  }

  assert {
    condition     = oci_core_volume.data["ash1-data"].size_in_gbs == "150" && oci_core_volume.data["ash1-data"].vpus_per_gb == "10"
    error_message = "ash1-data should plan at 150 GB and 10 VPUs/GB, filling the 200 GB cap with a 50 GB boot volume."
  }

  assert {
    condition     = oci_core_volume.data["ash1-data"].availability_domain == "AD-1"
    error_message = "ad = 1 should map to the first availability domain."
  }
}

run "default_volumes" {
  command = plan

  assert {
    condition     = keys(oci_core_volume.data) == ["ash1-data"]
    error_message = "The default volumes map should plan only ash1-data."
  }

  assert {
    condition     = oci_core_volume.data["ash1-data"].size_in_gbs == "150"
    error_message = "The default ash1-data should be 150 GB."
  }
}

run "default_nodes" {
  command = plan

  assert {
    condition     = keys(module.node) == ["ash1"] && keys(tailscale_tailnet_key.node) == ["ash1"]
    error_message = "The default nodes map should plan only ash1 and its key."
  }

  assert {
    condition     = var.nodes.ash1.ocpus == 4 && var.nodes.ash1.memory_gb == 24 && var.nodes.ash1.boot_gb == 50 && var.nodes.ash1.volume == "ash1-data"
    error_message = "The default ash1 should be 4 OCPUs and 24 GB with a 50 GB boot volume on ash1-data."
  }

  assert {
    condition     = sum([for n in values(var.nodes) : n.boot_gb]) + sum([for v in values(var.volumes) : v.size_gb]) == 200
    error_message = "The defaults should total 200 GB: one 50 GB boot volume and the 150 GB ash1-data."
  }

  assert {
    condition     = tailscale_tailnet_key.node["ash1"].reusable == false && tailscale_tailnet_key.node["ash1"].preauthorized == true && tailscale_tailnet_key.node["ash1"].ephemeral == false
    error_message = "The ash1 key should be single-use, preauthorized and not ephemeral."
  }

  assert {
    condition     = tailscale_tailnet_key.node["ash1"].expiry == 3600 && tailscale_tailnet_key.node["ash1"].recreate_if_invalid == "never" && tailscale_tailnet_key.node["ash1"].tags == toset(["tag:server"])
    error_message = "The ash1 key should expire in an hour, never be recreated when invalid and carry tag:server."
  }

  assert {
    condition     = tailscale_tailnet_key.node["ash1"].description == "ash1 generation 7"
    error_message = "The ash1 key description should name the node and its generation."
  }
}

run "too_many_ocpus" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 5, memory_gb = 24, boot_gb = 50, volume = "ash1-data", generation = 1 }
    }
  }

  expect_failures = [var.nodes]
}

run "too_much_memory" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 25, boot_gb = 50, volume = "ash1-data", generation = 1 }
    }
  }

  expect_failures = [var.nodes]
}

run "too_much_storage" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 24, boot_gb = 50, volume = "ash1-data", generation = 1 }
    }
    volumes = {
      "ash1-data" = { size_gb = 151, ad = 1 }
    }
  }

  expect_failures = [var.volumes]
}

run "boot_counts_toward_storage" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 24, boot_gb = 151, volume = "ash1-data", generation = 1 }
    }
  }

  expect_failures = [var.volumes]
}

run "boot_below_minimum" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 24, boot_gb = 49, volume = "ash1-data", generation = 1 }
    }
  }

  expect_failures = [var.nodes]
}

run "too_much_storage_without_nodes" {
  command = plan

  variables {
    volumes = {
      "ash1-data" = { size_gb = 150, ad = 1 }
      "ash2-data" = { size_gb = 51, ad = 2 }
    }
  }

  expect_failures = [var.volumes]
}

run "missing_volume_key" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 24, boot_gb = 50, volume = "ash9-data", generation = 1 }
    }
  }

  expect_failures = [var.volumes]
}

run "ad_out_of_range" {
  command = plan

  variables {
    volumes = {
      "ash1-data" = { size_gb = 50, ad = 4 }
    }
  }

  expect_failures = [var.volumes]
}

run "volume_below_minimum" {
  command = plan

  variables {
    volumes = {
      "ash1-data" = { size_gb = 49, ad = 1 }
    }
  }

  expect_failures = [var.volumes]
}
