package demo.s3_ingenua

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_s3_bucket"
	rc.change.after.acl in {"public-read", "public-read-write"}
	msg := sprintf("%s es público.", [rc.address])
}
