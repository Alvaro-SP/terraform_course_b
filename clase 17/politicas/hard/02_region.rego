package hard.region

regiones_permitidas := {"us-east-1"}

deny contains msg if {
	region := input.variables.aws_region.value
	not region in regiones_permitidas
	msg := sprintf(
		"La región '%s' no está aprobada. Usa: %s.",
		[region, concat(", ", regiones_permitidas)],
	)
}

deny contains msg if {
	region := input.configuration.provider_config.aws.expressions.region.constant_value
	not region in regiones_permitidas
	msg := sprintf("Región '%s' escrita a mano en el provider y no aprobada.", [region])
}
