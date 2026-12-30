(ns sample-app.core-test
  (:require [clojure.test :as t]
            [sample-app.core :as app]))

(t/deftest greeting
  (t/is (= "Hello from sampleapp!" (app/greeting))))

(defn -main []
  (when-not (t/successful? (t/run-tests 'sample-app.core-test))
    (System/exit 1)))
