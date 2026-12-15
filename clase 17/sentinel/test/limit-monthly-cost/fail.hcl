mock "tfrun" {
  module {
    source = "../../testdata/mock-tfrun-excedido.sentinel"
  }
}

test {
  rules = {
    main = false
  }
}
