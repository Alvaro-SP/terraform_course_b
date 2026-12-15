package advisory.imdsv2

warn contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_instance"
	rc.change.after != null
	not exige_imdsv2(rc.change.after)
	msg := sprintf("%s no exige IMDSv2. Agrega metadata_options { http_tokens = \"required\" }.", [rc.address])
}

exige_imdsv2(instancia) if instancia.metadata_options[_].http_tokens == "required"
