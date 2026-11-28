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
}

variables {
  region         = "us-ashburn-1"
  compartment_id = "ocid1.compartment.oc1..test"
}

run "within_caps" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 24, volume = "ash1-data", generation = 1 }
    }
    volumes = {
      "ash1-data" = { size_gb = 100, ad = 1 }
    }
  }

  assert {
    condition     = oci_core_volume.data["ash1-data"].size_in_gbs == "100" && oci_core_volume.data["ash1-data"].vpus_per_gb == "10"
    error_message = "ash1-data should plan at 100 GB and 10 VPUs/GB."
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
    condition     = oci_core_volume.data["ash1-data"].size_in_gbs == "50"
    error_message = "The default ash1-data should be 50 GB."
  }
}

run "too_many_ocpus" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 5, memory_gb = 24, volume = "ash1-data", generation = 1 }
    }
  }

  expect_failures = [var.nodes]
}

run "too_much_memory" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 25, volume = "ash1-data", generation = 1 }
    }
  }

  expect_failures = [var.nodes]
}

run "too_much_storage" {
  command = plan

  variables {
    nodes = {
      ash1 = { ocpus = 4, memory_gb = 24, volume = "ash1-data", generation = 1 }
    }
    volumes = {
      "ash1-data" = { size_gb = 101, ad = 1 }
    }
  }

  expect_failures = [var.volumes]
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
      ash1 = { ocpus = 4, memory_gb = 24, volume = "ash9-data", generation = 1 }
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
