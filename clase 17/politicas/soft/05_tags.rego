package soft.tags

obligatorios := {"Owner", "CostCenter", "Environment"}

etiquetable(rc) if "tags_all" in object.keys(rc.change.after)

etiquetable(rc) if rc.change.after_unknown.tags_all == true

default_tags := object.get(
	input.configuration.provider_config.aws.expressions,
	["default_tags", 0, "tags", "constant_value"],
	{},
)

tags_efectivos(rc) := rc.change.after.tags_all if {
	is_object(rc.change.after.tags_all)
} else := object.union(default_tags, tags_propios(rc))

tags_propios(rc) := rc.change.after.tags if is_object(rc.change.after.tags)

else := {}

deny contains msg if {
	some rc in input.resource_changes
	rc.mode == "managed"
	rc.change.after != null
	etiquetable(rc)

	presentes := {t | some t, valor in tags_efectivos(rc); valor != ""}
	faltan := obligatorios - presentes
	count(faltan) > 0

	msg := sprintf("%s: falta(n) %s. Agrégalos en default_tags.", [rc.address, concat(", ", faltan)])
}
