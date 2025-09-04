#!/bin/bash

set -e

echo "========================================="
echo "Lua Redis Auth with nginx-ingress-controller"
echo "========================================="

echo "1. Creating Kind cluster..."
kind create cluster --config kind-config.yaml

echo ""
echo "2. Waiting for cluster to be ready..."
kubectl wait --for=condition=Ready nodes --all --timeout=60s

echo ""
echo "3. Deploying Redis and test app..."
kubectl apply -f k8s/redis.yaml
kubectl apply -f k8s/test-app.yaml

echo ""
echo "4. Setting up nginx-ingress-controller with custom plugin..."
kubectl apply -f k8s/nginx-ingress-setup.yaml

echo ""
echo "5. Creating Lua plugin for nginx-ingress..."
kubectl apply -f k8s/auth-lua-plugin.yaml

echo ""
echo "6. Waiting for ingress controller to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/nginx-ingress-controller -n ingress-nginx

echo ""
echo "7. Creating ingress with authentication..."
kubectl apply -f k8s/ingress-with-auth.yaml

echo ""
echo "8. Waiting for all pods to be ready..."
kubectl wait --for=condition=Ready pods --all -n auth-system --timeout=120s
kubectl wait --for=condition=Ready pods --all -n ingress-nginx --timeout=120s

echo ""
echo "========================================="
echo "Setup Complete!"
echo "========================================="
echo ""
echo "nginx-ingress-controller with custom Lua plugin is running!"
echo ""
echo "Service is available at: http://localhost:8080"
echo ""
echo "To manage sessions, use:"
echo "  ./scripts/manage-sessions.sh help"
echo ""
echo "To test the setup:"
echo "  ./test.sh"
echo ""
echo "To clean up:"
echo "  ./cleanup.sh"
echo ""