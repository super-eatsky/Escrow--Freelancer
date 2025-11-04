#!/bin/bash

# API-Based Balance Checker (No Node Required)
# This script checks balances using public APIs instead of local node

echo "🔍 Checking Escrow Balances (API-Based)..."

# Script address
SCRIPT_ADDRESS="addr_test1wrae375x9fq2688cfcraswnr9sgwvnr0aqvqtx77rglg33qrztgve"
WALLET_ADDRESS=$(cat payment.addr 2>/dev/null || echo "addr_test1qrtta0c3ek0q7svnuexck39pk4j2gfaq7hskh5ynz785a2uu8x7wgwnnknnpduzf0mlu6guwlk5j5lwf9k7zk5w07k7sxs86ta")

echo "📊 Script Address Balance:"
SCRIPT_DATA=$(curl -s -X POST -H 'Content-Type: application/json' \
  -d "{\"_addresses\":[\"$SCRIPT_ADDRESS\"]}" \
  https://preprod.koios.rest/api/v1/address_utxos)

echo "$SCRIPT_DATA" | jq -r '.[] | "   TX: \(.tx_hash)#\(.tx_index) - \(.value | tonumber / 1000000) ADA"'

echo ""
echo "💰 Wallet Balance:"
WALLET_DATA=$(curl -s -X POST -H 'Content-Type: application/json' \
  -d "{\"_addresses\":[\"$WALLET_ADDRESS\"]}" \
  https://preprod.koios.rest/api/v1/address_utxos)

WALLET_TOTAL=$(echo "$WALLET_DATA" | jq -r '[.[] | .value | tonumber] | add // 0')
echo "   Total: $((WALLET_TOTAL / 1000000)) ADA"

if [ "$WALLET_TOTAL" -gt 0 ]; then
    echo "$WALLET_DATA" | jq -r '.[] | "   TX: \(.tx_hash)#\(.tx_index) - \(.value | tonumber / 1000000) ADA"'
else
    echo "   ⚠️  No UTXOs found - need test ADA for collateral"
    echo "   💡 Get test ADA from: https://testnets.cardano.org/en/testnets/cardano/tools/faucet/"
    echo "   📝 Address: $WALLET_ADDRESS"
fi

echo ""
echo "✅ Balance check complete (no local node required)"
