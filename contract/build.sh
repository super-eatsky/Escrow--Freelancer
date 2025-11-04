#!/usr/bin/env bash

set -e

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🚀 Building Freelancer Escrow Plutus Smart Contract"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if we're in a Nix shell
if [ -z "$IN_NIX_SHELL" ]; then
    echo "⚠️  Not in Nix shell. Entering Nix development environment..."
    nix-shell --run "./build.sh"
    exit $?
fi

echo "✅ Running in Nix development environment"
echo ""

# Update cabal
echo "📦 Updating Cabal package index..."
cabal update

# Clean previous builds
echo "🧹 Cleaning previous build artifacts..."
cabal clean

# Build the project
echo "🔨 Building Plutus smart contract..."
cabal build all -j

# Run the validator
echo "🎯 Running validator to generate Plutus script..."
cabal run escrow-contract

# Verify output
if [ -f "escrow-validator.plutus" ]; then
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✅ BUILD SUCCESSFUL!"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "📄 Generated file: escrow-validator.plutus"
    echo "📊 File size: $(ls -lh escrow-validator.plutus | awk '{print $5}')"
    echo ""
    echo "🎯 Next Steps:"
    echo "  1. Calculate script address:"
    echo "     cardano-cli address build --payment-script-file escrow-validator.plutus --testnet-magic 1"
    echo ""
    echo "  2. Deploy to Cardano testnet"
    echo "  3. Test the contract"
    echo ""
else
    echo "❌ ERROR: escrow-validator.plutus not generated"
    exit 1
fi

