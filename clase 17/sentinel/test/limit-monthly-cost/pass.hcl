mock "tfrun" {
  module {
    source = "../../testdata/mock-tfrun-dentro.sentinel"
  }
}

test {
  rules = {
    main = true
  }
}
