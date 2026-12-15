package soft_test

import data.advisory.imdsv2
import data.lib.costos
import data.soft.presupuesto
import data.soft.tags

precios := {
	"limite_mensual_usd": 500,
	"horas_mes": 730,
	"precio_hora_usd": {"us-east-1": {"t3.micro": 0.0104, "t3.large": 0.0832}},
}

instancia(nombre, tipo) := {
	"address": sprintf("aws_instance.%s", [nombre]),
	"mode": "managed",
	"type": "aws_instance",
	"change": {"actions": ["create"], "before": null, "after": {"instance_type": tipo}, "after_unknown": {}},
}

plan_ec2(cambios) := {"variables": {"aws_region": {"value": "us-east-1"}}, "resource_changes": cambios}

test_costo_de_una_t3_micro if {
	costos.delta == 7.592 with input as plan_ec2([instancia("a", "t3.micro")]) with data.costos as precios
}

test_plan_sin_instancias_imprime_cero if {
	costos.usd(costos.delta) == "0.00" with input as plan_ec2([]) with data.costos as precios
}

test_presupuesto_bajo_el_limite_pasa if {
	count(presupuesto.deny) == 0 with input as plan_ec2([instancia("a", "t3.large")]) with data.costos as precios
}

test_presupuesto_excedido_falla if {
	cambios := [instancia(sprintf("w%d", [i]), "t3.large") | some i in numbers.range(1, 9)]
	count(presupuesto.deny) == 1 with input as plan_ec2(cambios) with data.costos as precios
}

test_tipo_sin_precio_falla_cerrado if {
	count(presupuesto.deny) == 1 with input as plan_ec2([instancia("a", "x9.mega")]) with data.costos as precios
}

completos := {"Owner": "ana", "CostCenter": "CC-1", "Environment": "dev"}

con_tags(after, unknown) := {"resource_changes": [{
	"address": "aws_vpc.x", "mode": "managed", "type": "aws_vpc",
	"change": {"actions": ["create"], "before": null, "after": after, "after_unknown": unknown},
}]}

test_tags_completos_pasa if {
	count(tags.deny) == 0 with input as con_tags({"tags": completos, "tags_all": completos}, {})
}

test_falta_un_tag_falla if {
	parcial := {"Owner": "ana", "CostCenter": "CC-1"}
	count(tags.deny) == 1 with input as con_tags({"tags": parcial, "tags_all": parcial}, {})
}

test_tags_all_desconocido_sin_default_tags_falla if {
	count(tags.deny) == 1 with input as con_tags({"tags": null}, {"tags_all": true})
}

test_tags_all_desconocido_con_default_tags_pasa if {
	entrada := object.union(
		con_tags({"tags": null}, {"tags_all": true}),
		{"configuration": {"provider_config": {"aws": {"expressions": {"default_tags": [{"tags": {"constant_value": completos}}]}}}}},
	)
	count(tags.deny) == 0 with input as entrada
}

test_tag_vacio_no_cuenta if {
	vacio := {"Owner": "", "CostCenter": "CC-1", "Environment": "dev"}
	count(tags.deny) == 1 with input as con_tags({"tags": vacio, "tags_all": vacio}, {})
}

test_imdsv2_exigido_no_avisa if {
	rc := object.union(instancia("a", "t3.micro"), {"change": {"after": {"instance_type": "t3.micro", "metadata_options": [{"http_tokens": "required"}]}}})
	count(imdsv2.warn) == 0 with input as {"resource_changes": [rc]}
}

test_imdsv2_opcional_avisa if {
	count(imdsv2.warn) == 1 with input as {"resource_changes": [instancia("a", "t3.micro")]}
}
