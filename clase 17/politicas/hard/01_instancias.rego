package hard.instancias

tipos_permitidos := {"t3.micro", "t3.small", "t3.medium", "t3.large"}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_instance"
	rc.change.after != null

	tipo := rc.change.after.instance_type
	not tipo in tipos_permitidos

	msg := sprintf(
		"%s usa '%s'. Tipos permitidos: %s.",
		[rc.address, tipo, concat(", ", tipos_permitidos)],
	)
}
