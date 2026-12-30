(ns sample-app.cli
  (:require [sample-app.core :as app])
  (:gen-class))

(defn -main [& _]
  (println (app/greeting)))
