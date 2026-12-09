locals {
  server = {
    usages = ["digital_signature", "key_encipherment", "server_auth", "client_auth"]
  }
  peer = {
    usages = ["digital_signature", "key_encipherment", "server_auth", "client_auth"]
  }
  client = {
    usages = ["digital_signature", "key_encipherment", "server_auth", "client_auth"]
  }
  certs = {
    server = tls_locally_signed_cert.server_crt
    peer   = tls_locally_signed_cert.peer_crt
    client = tls_locally_signed_cert.client_crt
    ca     = tls_self_signed_cert.etcd_ca_cert
  }
  keys = {
    server = tls_private_key.server_key
    peer   = tls_private_key.peer_key
    client = tls_private_key.client_key
  }

  members = [
    for index, fixed_ip in var.controlplane_fixed_ips : {
      hostname   = "${var.clustername}-controlplane-${index}"
      private_ip = fixed_ip
    }
  ]

  controlplane_configs = [
    for index, fixed_ip in var.controlplane_fixed_ips :
    templatefile(
      "${path.module}/templates/controlplane_butane_yaml.tftpl",
      {
        files = [
          {
            path    = "/etc/ssl/etcd/etcd-ca.crt"
            content = tls_self_signed_cert.etcd_ca_cert.cert_pem
            user    = "etcd"
            mode    = "0444"
          },
          {
            path    = "/etc/ssl/etcd/server/server.crt"
            content = local.certs.server[index].cert_pem
            user    = "etcd"
            mode    = "0400"
          },
          {
            path    = "/etc/ssl/etcd/server/server.key"
            content = local.keys.server[index].private_key_pem
            user    = "etcd"
            mode    = "0400"
          },
          {
            path    = "/etc/ssl/etcd/server/peer.crt"
            content = local.certs.peer[index].cert_pem
            user    = "etcd"
            mode    = "0400"
          },
          {
            path    = "/etc/ssl/etcd/server/peer.key"
            content = local.keys.peer[index].private_key_pem
            user    = "etcd"
            mode    = "0400"
          },
          {
            path    = "/etc/ssl/etcd/client/client.crt"
            content = local.certs.client[index].cert_pem
            user    = "kube-apiserver"
            mode    = "0440"
          },
          {
            path    = "/etc/ssl/etcd/client/client.key"
            content = local.keys.client[index].private_key_pem
            user    = "kube-apiserver"
            mode    = "0440"
          }
        ]
        hostname    = "${var.clustername}-controlplane-${index}"
        members     = local.members
        private_ip  = fixed_ip
        clustername = var.clustername
      }
    )
  ]
  worker_config = templatefile("${path.module}/templates/worker_butane_yaml.tftpl", {})
}

resource "tls_private_key" "etcd_ca_key" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P384"
}

resource "tls_self_signed_cert" "etcd_ca_cert" {
  private_key_pem = tls_private_key.etcd_ca_key.private_key_pem

  is_ca_certificate = true

  subject {
    common_name = "Etcd CA"
  }

  validity_period_hours = 85440 //  3650 days, about 10 years

  allowed_uses = [
    "digital_signature",
    "cert_signing",
    "crl_signing",
  ]
}

resource "tls_private_key" "server_key" {
  count = length(var.controlplane_fixed_ips)

  algorithm   = "ECDSA"
  ecdsa_curve = "P384"
}

resource "tls_cert_request" "server_csr" {
  count           = length(var.controlplane_fixed_ips)
  private_key_pem = tls_private_key.server_key[count.index].private_key_pem

  subject {
    common_name = "${var.clustername}-controlplane-${count.index}"
  }

  ip_addresses = [var.controlplane_fixed_ips[count.index], "127.0.0.1"]
}

resource "tls_locally_signed_cert" "server_crt" {
  count = length(var.controlplane_fixed_ips)

  cert_request_pem   = tls_cert_request.server_csr[count.index].cert_request_pem
  ca_private_key_pem = tls_private_key.etcd_ca_key.private_key_pem
  ca_cert_pem        = tls_self_signed_cert.etcd_ca_cert.cert_pem

  validity_period_hours = 85440

  allowed_uses = local.server.usages
}

resource "tls_private_key" "peer_key" {
  count = length(var.controlplane_fixed_ips)

  algorithm   = "ECDSA"
  ecdsa_curve = "P384"
}

resource "tls_cert_request" "peer_csr" {
  count           = length(var.controlplane_fixed_ips)
  private_key_pem = tls_private_key.peer_key[count.index].private_key_pem

  subject {
    common_name = var.controlplane_fixed_ips[count.index]
  }

  ip_addresses = [var.controlplane_fixed_ips[count.index]]
}

resource "tls_locally_signed_cert" "peer_crt" {
  count = length(var.controlplane_fixed_ips)

  cert_request_pem   = tls_cert_request.peer_csr[count.index].cert_request_pem
  ca_private_key_pem = tls_private_key.etcd_ca_key.private_key_pem
  ca_cert_pem        = tls_self_signed_cert.etcd_ca_cert.cert_pem

  validity_period_hours = 85440

  allowed_uses = local.peer.usages
}

resource "tls_private_key" "client_key" {
  count = length(var.controlplane_fixed_ips)

  algorithm   = "ECDSA"
  ecdsa_curve = "P384"
}

resource "tls_cert_request" "client_csr" {
  count           = length(var.controlplane_fixed_ips)
  private_key_pem = tls_private_key.client_key[count.index].private_key_pem

  subject {
    common_name = "127.0.0.1"
  }

  dns_names    = ["localhost"]
  ip_addresses = ["127.0.0.1"]
}

resource "tls_locally_signed_cert" "client_crt" {
  count = length(var.controlplane_fixed_ips)

  cert_request_pem   = tls_cert_request.client_csr[count.index].cert_request_pem
  ca_private_key_pem = tls_private_key.etcd_ca_key.private_key_pem
  ca_cert_pem        = tls_self_signed_cert.etcd_ca_cert.cert_pem

  validity_period_hours = 85440

  allowed_uses = local.client.usages
}

data "ct_config" "worker_ignition" {
  strict  = true
  content = local.worker_config

  snippets = var.worker_user_data != null ? [
    var.worker_user_data
  ] : []
}

data "ct_config" "controlplane_ignition" {
  count   = length(var.controlplane_fixed_ips)
  strict  = true
  content = local.controlplane_configs[count.index]

  snippets = var.controlplane_user_data != null ? [
    var.controlplane_user_data
  ] : []
}
