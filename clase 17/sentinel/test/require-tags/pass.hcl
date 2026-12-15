mock "tfplan/v2" {
  module {
    source = "../../testdata/mock-tfplan-corregido.sentinel"
  }
}

test {
  rules = {
    main = true
  }
}
