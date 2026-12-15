mock "tfplan/v2" {
  module {
    source = "../../testdata/mock-tfplan-con-errores.sentinel"
  }
}

test {
  rules = {
    main = false
  }
}
