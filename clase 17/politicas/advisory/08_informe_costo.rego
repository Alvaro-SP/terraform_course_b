package advisory.informe_costo

import data.lib.costos

warn contains msg if {
	count(costos.instancias) > 0
	msg := sprintf(
		"Costo EC2 en %s: antes USD %s/mes → después USD %s/mes (delta %s).",
		[costos.region, costos.usd(costos.antes), costos.usd(costos.despues), costos.usd(costos.delta)],
	)
}
