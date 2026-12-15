package demo_test

import data.demo.s3_ingenua

test_la_ingenua_no_ve_la_acl_separada if {
	entrada := {"resource_changes": [{
		"address": "aws_s3_bucket_acl.f", "mode": "managed", "type": "aws_s3_bucket_acl",
		"change": {"actions": ["create"], "before": null, "after": {"acl": "public-read"}},
	}]}

	count(s3_ingenua.deny) == 0 with input as entrada
}
