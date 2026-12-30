(require "greeting.scm")

(unless (equal? (greeting) "Hello from sampleapp!")
  (error "Unexpected greeting"))
