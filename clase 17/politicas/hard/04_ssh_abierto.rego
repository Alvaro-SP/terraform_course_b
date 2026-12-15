package hard.ssh_abierto

puertos_admin := {22, 3389}

todo_el_mundo := {"0.0.0.0/0", "::/0"}

reglas contains regla if {
	some rc in input.resource_changes
	rc.type == "aws_vpc_security_group_ingress_rule"
	r := rc.change.after
	r != null
	regla := {
		"quien": rc.address, "desde": r.from_port, "hasta": r.to_port, "protocolo": r.ip_protocol,
		"cidrs": {c | some c in [r.cidr_ipv4, r.cidr_ipv6]; c != null},
	}
}

reglas contains regla if {
	some rc in input.resource_changes
	rc.type == "aws_security_group_rule"
	r := rc.change.after
	r.type == "ingress"
	regla := {
		"quien": rc.address, "desde": r.from_port, "hasta": r.to_port, "protocolo": r.protocol,
		"cidrs": {c | some lista in [r.cidr_blocks, r.ipv6_cidr_blocks]; some c in lista},
	}
}

reglas contains regla if {
	some rc in input.resource_changes
	rc.type == "aws_security_group"
	some r in rc.change.after.ingress
	regla := {
		"quien": rc.address, "desde": r.from_port, "hasta": r.to_port, "protocolo": r.protocol,
		"cidrs": {c | some lista in [r.cidr_blocks, r.ipv6_cidr_blocks]; some c in lista},
	}
}

incluye(regla, _) if regla.protocolo == "-1"

incluye(regla, puerto) if {
	regla.desde <= puerto
	puerto <= regla.hasta
}

deny contains msg if {
	some regla in reglas
	some puerto in puertos_admin
	incluye(regla, puerto)
	some cidr in regla.cidrs
	cidr in todo_el_mundo
	msg := sprintf("%s abre el puerto %d a %s. Limita el CIDR a tu IP (x.x.x.x/32).", [regla.quien, puerto, cidr])
}
