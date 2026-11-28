locals {
  admin_login = "jaewonmichael@gmail.com"
}

resource "tailscale_acl" "this" {
  overwrite_existing_content = true

  acl = jsonencode({
    tagOwners = {
      "tag:server" = ["autogroup:admin"]
    }

    grants = [
      {
        src = ["autogroup:member"]
        dst = ["autogroup:self"]
        ip  = ["*"]
      },
      {
        src = ["autogroup:member"]
        dst = ["tag:server"]
        ip  = ["*"]
      },
      {
        src = ["tag:server"]
        dst = ["tag:server"]
        ip  = ["*"]
      },
    ]

    ssh = [
      {
        action = "check"
        src    = ["autogroup:admin"]
        dst    = ["tag:server"]
        users  = ["ubuntu"]
      },
    ]

    tests = [
      {
        src    = local.admin_login
        accept = ["tag:server:22", "tag:server:443"]
      },
      {
        src    = "tag:server"
        accept = ["tag:server:22"]
      },
      {
        src  = "tag:server"
        deny = ["${local.admin_login}:22"]
      },
    ]

    sshTests = [
      {
        src   = local.admin_login
        dst   = ["tag:server"]
        check = ["ubuntu"]
        deny  = ["root"]
      },
    ]
  })
}
