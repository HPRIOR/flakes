let test_message () =
  Alcotest.(check string) "greeting" "Hello from sampleapp!" (Greeting.message ())
;;

let () =
  Alcotest.run
    "Greeting"
    [ "message", [ Alcotest.test_case "project name" `Quick test_message ] ]
;;
