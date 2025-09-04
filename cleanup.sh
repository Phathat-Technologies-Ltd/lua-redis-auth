#!/bin/bash

echo "Cleaning up Lua Redis Auth lab..."

echo "Deleting Kind cluster..."
kind delete cluster --name lua-redis-auth

echo "Cleanup complete!"