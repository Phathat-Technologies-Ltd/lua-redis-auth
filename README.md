# Lua Redis Auth Lab

A Kubernetes lab environment demonstrating cookie-based authentication using custom-built Nginx with compiled Lua modules and Redis for session revocation.

## Architecture

- **Kind**: Local Kubernetes cluster
- **Redis**: Stores revoked session IDs
- **Custom Nginx**: Built with compiled Lua modules for auth checks
  - `ngx_http_lua_module` (HTTP Lua)
  - `ngx_stream_lua_module` (Stream Lua) 
  - `lua-upstream-nginx-module` (Upstream helpers)
  - `ngx_devel_kit` (NDK - required by Lua modules)
- **Test App**: Simple HTTP echo service as backend

## How It Works

1. Nginx intercepts all incoming requests
2. Lua script checks for `session_id` cookie
3. If cookie exists, checks Redis for revocation status
4. Returns 401 if session is revoked, otherwise proxies to backend

## Quick Start

```bash
# Setup the environment
./setup.sh

# Run tests
./test.sh

# Manage sessions
./scripts/manage-sessions.sh help
```

## Session Management

```bash
# Revoke a session
./scripts/manage-sessions.sh revoke <session_id>

# Restore a session
./scripts/manage-sessions.sh restore <session_id>

# List revoked sessions
./scripts/manage-sessions.sh list

# Clear all revoked sessions
./scripts/manage-sessions.sh clear
```

## Testing

```bash
# Test without cookie (allowed)
curl http://localhost:8080

# Test with cookie (check if revoked)
curl -H "Cookie: session_id=abc123" http://localhost:8080

# Revoke and test
./scripts/manage-sessions.sh revoke abc123
curl -H "Cookie: session_id=abc123" http://localhost:8080  # Returns 401
```

## Monitoring

```bash
# View Nginx logs
kubectl logs -n auth-system -l app=nginx-lua -f

# Check pod status
kubectl get pods -n auth-system

# Access Redis CLI
kubectl exec -it -n auth-system deploy/redis -- redis-cli
```

## Cleanup

```bash
./cleanup.sh
```

## Files

- `Dockerfile`: Custom nginx build with Lua modules
- `build-image.sh`: Docker image build script
- `rebuild-nginx.sh`: Quick rebuild for development
- `kind-config.yaml`: Kind cluster configuration
- `k8s/`: Kubernetes manifests
  - `redis.yaml`: Redis deployment
  - `test-app.yaml`: Backend test application
  - `nginx-config.yaml`: Nginx configuration
  - `lua-scripts-configmap.yaml`: Lua authentication script
  - `nginx-deployment.yaml`: Custom nginx deployment
- `scripts/manage-sessions.sh`: Session management CLI
- `setup.sh`: Complete setup script (builds image + deploys)
- `test.sh`: Test suite
- `cleanup.sh`: Cleanup script
- `QUICKSTART.md`: Quick start guide