mock "tfrun" {
  module {
    source = "../../testdata/mock-tfrun-sin-estimado.sentinel"
  }
}

test {
  rules = {
    main = true
  }
}
