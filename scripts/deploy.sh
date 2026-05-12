#!/usr/bin/env bash
set -euo pipefail

RG="${RG:-rg-aks-agic-brazilsouth}"
AKS_NAME="${AKS_NAME:-aks-agic-bs}"
ACR_NAME="${ACR_NAME:-acrakssamplebs01}"

az aks get-credentials -g "$RG" -n "$AKS_NAME" --overwrite-existing

ACR_LOGIN_SERVER="$(az acr show -n "$ACR_NAME" -g "$RG" --query loginServer -o tsv)"

kubectl apply -f k8s/namespace.yaml

sed "s|<ACR_LOGIN_SERVER>|${ACR_LOGIN_SERVER}|g" k8s/app1-deployment.yml | kubectl apply -f -
sed "s|<ACR_LOGIN_SERVER>|${ACR_LOGIN_SERVER}|g" k8s/app2-deployment.yml | kubectl apply -f -

kubectl apply -f k8s/ingress.yaml

kubectl -n apps get deploy,svc,ingress
