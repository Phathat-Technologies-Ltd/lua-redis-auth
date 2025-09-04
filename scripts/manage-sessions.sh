#!/bin/bash

REDIS_POD=""
NAMESPACE="auth-system"

get_redis_pod() {
    REDIS_POD=$(kubectl get pods -n $NAMESPACE -l app=redis -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    if [ -z "$REDIS_POD" ]; then
        echo "Error: Redis pod not found. Make sure the cluster is running and Redis is deployed."
        exit 1
    fi
}

revoke_session() {
    local session_id=$1
    if [ -z "$session_id" ]; then
        echo "Error: Session ID is required"
        exit 1
    fi
    
    get_redis_pod
    echo "Revoking session: $session_id"
    kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli SET "revoked:$session_id" "$(date '+%Y-%m-%d %H:%M:%S')"
    
    if [ $? -eq 0 ]; then
        echo "Session $session_id has been revoked"
        kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli EXPIRE "revoked:$session_id" 86400
        echo "Session will be removed from revocation list after 24 hours"
    else
        echo "Failed to revoke session"
        exit 1
    fi
}

restore_session() {
    local session_id=$1
    if [ -z "$session_id" ]; then
        echo "Error: Session ID is required"
        exit 1
    fi
    
    get_redis_pod
    echo "Restoring session: $session_id"
    kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli DEL "revoked:$session_id"
    
    if [ $? -eq 0 ]; then
        echo "Session $session_id has been restored"
    else
        echo "Failed to restore session"
        exit 1
    fi
}

list_revoked() {
    get_redis_pod
    echo "Listing all revoked sessions:"
    echo "================================"
    
    keys=$(kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli --raw KEYS "revoked:*" 2>/dev/null)
    
    if [ -z "$keys" ]; then
        echo "No revoked sessions found"
    else
        for key in $keys; do
            session_id=${key#revoked:}
            revoked_at=$(kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli GET "$key" 2>/dev/null)
            ttl=$(kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli TTL "$key" 2>/dev/null)
            
            echo "Session ID: $session_id"
            echo "Revoked at: $revoked_at"
            if [ "$ttl" -gt 0 ]; then
                echo "Expires in: $ttl seconds"
            fi
            echo "---"
        done
    fi
}

clear_all() {
    get_redis_pod
    echo "WARNING: This will clear ALL revoked sessions!"
    read -p "Are you sure? (yes/no): " confirm
    
    if [ "$confirm" = "yes" ]; then
        kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli --raw KEYS "revoked:*" | while read key; do
            kubectl exec -n $NAMESPACE $REDIS_POD -- redis-cli DEL "$key"
        done
        echo "All revoked sessions have been cleared"
    else
        echo "Operation cancelled"
    fi
}

usage() {
    cat << EOF
Usage: $0 <command> [options]

Commands:
    revoke <session_id>    - Revoke a session ID (mark as invalid)
    restore <session_id>   - Restore a revoked session ID  
    list                   - List all revoked sessions
    clear                  - Clear all revoked sessions
    help                   - Show this help message

Examples:
    $0 revoke abc123def456
    $0 restore abc123def456
    $0 list
    $0 clear

Note: Revoked sessions automatically expire after 24 hours
EOF
}

case "$1" in
    revoke)
        revoke_session "$2"
        ;;
    restore)
        restore_session "$2"
        ;;
    list)
        list_revoked
        ;;
    clear)
        clear_all
        ;;
    help|--help|-h)
        usage
        ;;
    *)
        echo "Error: Unknown command '$1'"
        echo ""
        usage
        exit 1
        ;;
esac