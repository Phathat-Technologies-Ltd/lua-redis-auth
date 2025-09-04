#!/bin/bash

echo "========================================="
echo "Testing Lua Redis Auth System"
echo "========================================="
echo ""

BASE_URL="http://localhost:8080"

echo "Test 1: Request without cookie (should succeed)"
echo "------------------------------------------------"
response=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL)
echo "Response code: $response"
if [ "$response" = "200" ]; then
    echo "✓ Test passed: Request without cookie succeeded"
else
    echo "✗ Test failed: Expected 200, got $response"
fi
echo ""

echo "Test 2: Request with valid session cookie (should succeed)"
echo "-----------------------------------------------------------"
response=$(curl -s -o /dev/null -w "%{http_code}" -H "Cookie: session_id=valid123" $BASE_URL)
echo "Response code: $response"
if [ "$response" = "200" ]; then
    echo "✓ Test passed: Request with valid session succeeded"
else
    echo "✗ Test failed: Expected 200, got $response"
fi
echo ""

echo "Test 3: Revoking session 'test123'"
echo "-----------------------------------"
./scripts/manage-sessions.sh revoke test123
echo ""

echo "Test 4: Request with revoked session cookie (should fail)"
echo "----------------------------------------------------------"
response=$(curl -s -o /dev/null -w "%{http_code}" -H "Cookie: session_id=test123" $BASE_URL)
echo "Response code: $response"
if [ "$response" = "401" ]; then
    echo "✓ Test passed: Request with revoked session returned 401"
else
    echo "✗ Test failed: Expected 401, got $response"
fi
echo ""

echo "Test 5: Full response from revoked session"
echo "-------------------------------------------"
curl -s -H "Cookie: session_id=test123" $BASE_URL
echo ""
echo ""

echo "Test 6: Restoring session 'test123'"
echo "------------------------------------"
./scripts/manage-sessions.sh restore test123
echo ""

echo "Test 7: Request with restored session cookie (should succeed)"
echo "--------------------------------------------------------------"
response=$(curl -s -o /dev/null -w "%{http_code}" -H "Cookie: session_id=test123" $BASE_URL)
echo "Response code: $response"
if [ "$response" = "200" ]; then
    echo "✓ Test passed: Request with restored session succeeded"
else
    echo "✗ Test failed: Expected 200, got $response"
fi
echo ""

echo "Test 8: List all revoked sessions"
echo "----------------------------------"
./scripts/manage-sessions.sh list
echo ""

echo "========================================="
echo "Testing Complete!"
echo "========================================="