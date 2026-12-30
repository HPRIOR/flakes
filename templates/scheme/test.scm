(use-modules (srfi srfi-64) (greeting))

(test-begin "cli")
(define runner (test-runner-current))
(test-equal "Hello from sampleapp!" (greeting))
(test-end "cli")
(exit (zero? (test-runner-fail-count runner)))
