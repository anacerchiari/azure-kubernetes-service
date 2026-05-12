#!/usr/bin/env bash
set -euo pipefail

RG="${RG:-rg-aks-agic-brazilsouth}"
ACR_NAME="${ACR_NAME:-acrakssamplebs01}"

az acr login -n "$ACR_NAME"

ACR_LOGIN_SERVER="$(az acr show -n "$ACR_NAME" -g "$RG" --query loginServer -o tsv)"

docker build -t "${ACR_LOGIN_SERVER}/app1:1.0.0" ./apps/app1
docker build -t "${ACR_LOGIN_SERVER}/app2:1.0.0" ./apps/app2

docker push "${ACR_LOGIN_SERVER}/app1:1.0.0"
docker push "${ACR_LOGIN_SERVER}/app2:1.0.0"

echo "ACR_LOGIN_SERVER=${ACR_LOGIN_SERVER}"
