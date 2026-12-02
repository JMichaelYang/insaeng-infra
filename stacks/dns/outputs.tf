output "wildcard" {
  description = "Wildcard name the record answers for."
  value       = "*.${var.subdomain}.${var.domain}"
}

output "ingress_ip" {
  description = "Public IPv4 address the wildcard points at."
  value       = porkbun_dns_record.apps_wildcard.content
}
