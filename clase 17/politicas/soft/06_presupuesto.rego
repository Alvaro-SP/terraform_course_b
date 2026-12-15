package soft.presupuesto

import data.lib.costos

limite := data.costos.limite_mensual_usd

deny contains msg if {
	costos.delta > limite
	msg := sprintf("El cambio suma USD %s/mes y el límite es USD %v/mes.", [costos.usd(costos.delta), limite])
}

deny contains msg if {
	some direccion in costos.sin_precio
	msg := sprintf("%s: no hay precio para su tipo en '%s'. Agrégalo en datos/precios.json.", [direccion, costos.region])
}
