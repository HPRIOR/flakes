import Greeting (greeting)

main :: IO ()
main = if greeting == "Hello from sampleapp!" then pure () else fail "unexpected greeting"
