#!/bin/bash
# Simplified Freelancer Escrow Deployment Script
# Deploys escrow smart contract on Cardano Preprod Testnet

set -euo pipefail

# --- Configuration ---
# Network
NETWORK_MAGIC=${NETWORK_MAGIC:-1}
API_BASE=${API_BASE:-"https://cardano-preprod.blockfrost.io/api/v0"}

# Blockfrost project id (required for API calls)
BLOCKFROST_PROJECT_ID=${BLOCKFROST_PROJECT_ID:-${PROJECT_ID:-}}

# Required files and addresses
if [ ! -f script.addr ]; then
  echo "❌ script.addr not found. Generate the script address first."; exit 1;
fi
if [ ! -f payment.addr ]; then
  echo "❌ payment.addr not found. Generate the wallet address first."; exit 1;
fi

SCRIPT_ADDRESS=$(cat script.addr)
WALLET_ADDRESS=$(cat payment.addr)
AMOUNT=20000000  # 20 ADA in lovelace

# Tools check
command -v jq >/dev/null 2>&1 || { echo "❌ Error: 'jq' is required"; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "❌ Error: 'curl' is required"; exit 1; }
command -v cardano-cli >/dev/null 2>&1 || { echo "❌ Error: 'cardano-cli' is required"; exit 1; }

if [ -z "${BLOCKFROST_PROJECT_ID}" ]; then
  echo "❌ BLOCKFROST_PROJECT_ID is not set."
  echo "   Export BLOCKFROST_PROJECT_ID with your Blockfrost project id and retry."
  exit 1
fi

# --- Helper: Blockfrost GET ---
bf_get() {
  local path="$1"
  curl -s -H "project_id: ${BLOCKFROST_PROJECT_ID}" "${API_BASE}${path}"
}

# --- Check wallet balance (via Blockfrost) ---
WALLET_BALANCE=$(bf_get "/addresses/${WALLET_ADDRESS}/utxos" | jq -r '[.[] | .amount[] | select(.unit=="lovelace") | .quantity | tonumber] | add // 0')

if [ "$WALLET_BALANCE" -lt $((AMOUNT + 5000000)) ]; then
  echo "❌ Insufficient funds"
  exit 1
fi

# --- Select a UTXO (first sufficient) ---
UTXOS_JSON=$(bf_get "/addresses/${WALLET_ADDRESS}/utxos?order=desc")
UTXO_TX=$(echo "$UTXOS_JSON" | jq -r 'map(select((.amount[] | select(.unit=="lovelace") | .quantity | tonumber) >= 25000000)) | .[0].tx_hash')
UTXO_IX=$(echo "$UTXOS_JSON" | jq -r 'map(select((.amount[] | select(.unit=="lovelace") | .quantity | tonumber) >= 25000000)) | .[0].output_index')
UTXO_LOVELACE=$(echo "$UTXOS_JSON" | jq -r 'map(select((.amount[] | select(.unit=="lovelace") | .quantity | tonumber) >= 25000000)) | .[0].amount[] | select(.unit=="lovelace") | .quantity | tonumber')

if [ "$UTXO_TX" = "null" ]; then
  echo "❌ No UTXOs found"
  exit 1
fi

# --- Protocol parameters and tip from Blockfrost ---
BF_PARAMS=$(bf_get "/epochs/latest/parameters")
# Convert Blockfrost schema to cardano-cli protocol-parameters schema
echo "$BF_PARAMS" | jq '{
  minfeeA: (.min_fee_a // .minFeeA // 44),
  minfeeB: (.min_fee_b // .minFeeB // 155381),
  txFeePerByte: (.min_fee_a // .minFeeA // 44),
  txFeeFixed: (.min_fee_b // .minFeeB // 155381),
  maxBlockBodySize: (.max_block_size // 65536),
  maxBlockHeaderSize: (.max_block_header_size // 1100),
  maxTxSize: (.max_tx_size // 16384),
  maxValSize: ((.max_val_size // 5000) | tonumber),
  maxValueSize: ((.max_val_size // 5000) | tonumber),
  keyDeposit: ((.key_deposit // "2000000") | tonumber),
  stakeAddressDeposit: ((.key_deposit // "2000000") | tonumber),
  poolDeposit: ((.pool_deposit // "500000000") | tonumber),
  stakePoolDeposit: ((.pool_deposit // "500000000") | tonumber),
  prices: { mem: (.price_mem // 0.0577), step: (.price_step // 0.0000721) },
  executionUnitPrices: { priceMemory: (.price_mem // 0.0577), priceSteps: (.price_step // 0.0000721) },
  protocolVersion: { major: (.protocol_major_ver // 8), minor: (.protocol_minor_ver // 0) },
  maxTxExUnits: { memory: ((.max_tx_ex_mem // 14000000) | tonumber), steps: ((.max_tx_ex_steps // 10000000000) | tonumber) },
  maxBlockExUnits: { memory: ((.max_block_ex_mem // 62000000) | tonumber), steps: ((.max_block_ex_steps // 20000000000) | tonumber) },
  maxTxExecutionUnits: { memory: ((.max_tx_ex_mem // 14000000) | tonumber), steps: ((.max_tx_ex_steps // 10000000000) | tonumber) },
  maxBlockExecutionUnits: { memory: ((.max_block_ex_mem // 62000000) | tonumber), steps: ((.max_block_ex_steps // 20000000000) | tonumber) },
  collateralPercentage: (.collateral_percent // 150),
  maxCollateralInputs: (.max_collateral_inputs // 3),
  coinsPerUtxoByte: ((.coins_per_utxo_size // 4310) | tonumber),
  utxoCostPerByte: ((.coins_per_utxo_size // 4310) | tonumber),
  costModels: (.cost_models_raw // {}),
  extraPraosEntropy: null,
  a0: (.a0 // .pool_pledge_influence // 0.3),
  poolPledgeInfluence: (.a0 // .pool_pledge_influence // 0.3),
  rho: (.rho // .expansion_rate // 0.003),
  monetaryExpansion: (.rho // .expansion_rate // 0.003),
  tau: (.tau // .treasury_growth_rate // 0.2),
  treasuryCut: (.tau // .treasury_growth_rate // 0.2),
  minPoolCost: ((.min_pool_cost // 340000000) | tonumber),
  nOpt: (.n_opt // 500),
  eMax: (.e_max // 18),
  poolRetireMaxEpoch: (.e_max // 18),
  stakePoolTargetNum: (.n_opt // 500),
  decentralisationParam: (.decentralisation_param // .decentralization_param // 0),
  minUTxOValue: (.min_utxo_value // 0)
}' > protocol-params.json

CURRENT_SLOT=$(bf_get "/blocks/latest" | jq -r '.slot // 0')
TTL=$((CURRENT_SLOT + 3600))

# --- Create datum file ---
BUYER_PKH="0000000000000000000000000000000000000000000000000000000000000001"
SELLER_PKH="0000000000000000000000000000000000000000000000000000000000000002"
ARBITER_PKH="0000000000000000000000000000000000000000000000000000000000000003"
EXPIRY_TIME=1750000000
ESCROW_ID="657363726f775f30303031"  # "escrow_0001"

cat > datum-deploy.json << EOF
{
  "constructor": 0,
  "fields": [
    { "bytes": "$BUYER_PKH" },
    { "bytes": "$SELLER_PKH" },
    { "bytes": "$ARBITER_PKH" },
    { "int": $EXPIRY_TIME },
    { "bytes": "$ESCROW_ID" }
  ]
}
EOF

# --- Build transaction offline using build-estimate (auto fees/change) ---
cardano-cli conway transaction build-estimate \
  --protocol-params-file protocol-params.json \
  --total-utxo-value ${UTXO_LOVELACE} \
  --tx-in ${UTXO_TX}#${UTXO_IX} \
  --tx-out ${SCRIPT_ADDRESS}+${AMOUNT} \
  --tx-out-datum-hash-file datum-deploy.json \
  --change-address ${WALLET_ADDRESS} \
  --invalid-hereafter ${TTL} \
  --shelley-key-witnesses 1 \
  --out-file deploy-tx.raw

# --- Sign transaction ---
cardano-cli conway transaction sign \
  --tx-body-file deploy-tx.raw \
  --signing-key-file payment.skey \
  --testnet-magic ${NETWORK_MAGIC} \
  --out-file deploy-tx.signed

# --- Submit transaction via Blockfrost ---
SUBMIT_RES=$(curl -s -X POST \
  -H "project_id: ${BLOCKFROST_PROJECT_ID}" \
  -H "Content-Type: application/cbor" \
  --data-binary @deploy-tx.signed \
  "${API_BASE}/tx/submit")

if echo "$SUBMIT_RES" | grep -Eq '^[0-9a-f]{64}$'; then
  TX_HASH="$SUBMIT_RES"
  echo "✅ Deployment successful!"
  echo "   TX Hash: $TX_HASH"
  echo "   Explorer: https://preprod.cardanoscan.io/transaction/$TX_HASH"
else
  echo "❌ Deployment failed!"
  echo "   Error: $SUBMIT_RES"
  exit 1
fi
