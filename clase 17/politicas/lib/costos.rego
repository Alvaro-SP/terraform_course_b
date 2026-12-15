package lib.costos

region := input.variables.aws_region.value

precios := data.costos.precio_hora_usd[region]

mensual(recurso) := precios[recurso.instance_type] * data.costos.horas_mes

instancias := [rc | some rc in input.resource_changes; rc.type == "aws_instance"]

antes := sum([mensual(rc.change.before) | some rc in instancias; rc.change.before != null])

despues := sum([mensual(rc.change.after) | some rc in instancias; rc.change.after != null])

delta := despues - antes

usd(x) := sprintf("%.2f", [x]) if x != 0

usd(0) := "0.00"

sin_precio contains rc.address if {
	some rc in instancias
	rc.change.after != null
	not precios[rc.change.after.instance_type]
}
