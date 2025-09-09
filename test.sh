#!/bin/zsh

for i in {1..100}
do
  echo "Request #$i"
  curl -s http://localhost:5001 > /dev/null
done

echo "Prueba completada."
