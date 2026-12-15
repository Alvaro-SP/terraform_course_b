package hard.s3_publico

acl_prohibidas := {"public-read", "public-read-write", "authenticated-read"}

candados := {
	"block_public_acls",
	"block_public_policy",
	"ignore_public_acls",
	"restrict_public_buckets",
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type in {"aws_s3_bucket_acl", "aws_s3_bucket"}
	rc.change.after != null
	rc.change.after.acl in acl_prohibidas
	msg := sprintf("%s tiene acl = '%s'. Usa 'private'.", [rc.address, rc.change.after.acl])
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_s3_bucket_public_access_block"
	rc.change.after != null
	abiertos := {c | some c in candados; not rc.change.after[c] == true}
	count(abiertos) > 0
	msg := sprintf("%s: pon en true %s.", [rc.address, concat(", ", abiertos)])
}
