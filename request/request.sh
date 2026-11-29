#!/usr/bin/env bash

LOCAL_DIR=$(dirname $0)
echo $ROLE looks not inherited

envsubst < $LOCAL_DIR/params > tmp


curl "http://$ADDRESS:$PORT/$OLLAMA_PATH" \
  -H "Content-Type: application/json" \
  -d "$(<tmp)"
