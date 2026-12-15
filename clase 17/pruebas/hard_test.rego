package hard_test

import data.hard.instancias
import data.hard.region
import data.hard.s3_publico
import data.hard.ssh_abierto

crear(tipo, nombre, after) := {
	"address": sprintf("%s.%s", [tipo, nombre]),
	"mode": "managed",
	"type": tipo,
	"change": {"actions": ["create"], "before": null, "after": after, "after_unknown": {}},
}

plan(cambios) := {"resource_changes": cambios}

test_instancia_permitida_pasa if {
	count(instancias.deny) == 0 with input as plan([crear("aws_instance", "web", {"instance_type": "t3.medium"})])
}

test_instancia_gigante_falla if {
	count(instancias.deny) == 1 with input as plan([crear("aws_instance", "web", {"instance_type": "m5.24xlarge"})])
}

test_destruir_instancia_no_falla if {
	count(instancias.deny) == 0 with input as plan([crear("aws_instance", "vieja", null)])
}

test_region_aprobada_pasa if {
	count(region.deny) == 0 with input as {"variables": {"aws_region": {"value": "us-east-1"}}}
}

test_region_no_aprobada_falla if {
	count(region.deny) == 1 with input as {"variables": {"aws_region": {"value": "sa-east-1"}}}
}

test_region_escrita_en_provider_falla if {
	entrada := {"configuration": {"provider_config": {"aws": {"expressions": {"region": {"constant_value": "eu-west-1"}}}}}}
	count(region.deny) == 1 with input as entrada
}

test_acl_publica_en_recurso_aparte_falla if {
	count(s3_publico.deny) == 1 with input as plan([crear("aws_s3_bucket_acl", "f", {"acl": "public-read"})])
}

test_acl_privada_pasa if {
	count(s3_publico.deny) == 0 with input as plan([crear("aws_s3_bucket_acl", "f", {"acl": "private"})])
}

test_candado_abierto_falla if {
	bloqueo := {
		"block_public_acls": true, "block_public_policy": true,
		"ignore_public_acls": true, "restrict_public_buckets": false,
	}
	count(s3_publico.deny) == 1 with input as plan([crear("aws_s3_bucket_public_access_block", "f", bloqueo)])
}

regla(cidr, desde, hasta, proto) := crear("aws_vpc_security_group_ingress_rule", "r", {
	"cidr_ipv4": cidr, "cidr_ipv6": null,
	"from_port": desde, "to_port": hasta, "ip_protocol": proto,
})

test_https_al_mundo_pasa if {
	count(ssh_abierto.deny) == 0 with input as plan([regla("0.0.0.0/0", 443, 443, "tcp")])
}

test_ssh_al_mundo_falla if {
	count(ssh_abierto.deny) == 1 with input as plan([regla("0.0.0.0/0", 22, 22, "tcp")])
}

test_ssh_desde_una_ip_pasa if {
	count(ssh_abierto.deny) == 0 with input as plan([regla("203.0.113.10/32", 22, 22, "tcp")])
}

test_rango_completo_tambien_falla if {
	count(ssh_abierto.deny) == 2 with input as plan([regla("0.0.0.0/0", 0, 65535, "tcp")])
}

test_regla_inline_falla if {
	sg := {"ingress": [{"from_port": 22, "to_port": 22, "protocol": "tcp", "cidr_blocks": ["0.0.0.0/0"], "ipv6_cidr_blocks": []}]}
	count(ssh_abierto.deny) == 1 with input as plan([crear("aws_security_group", "viejo", sg)])
}
