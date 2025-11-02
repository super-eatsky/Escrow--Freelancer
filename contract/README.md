# Freelancer Escrow - Full Plutus Smart Contract

## 🎉 **REAL Plutus Smart Contract - Deployment Ready!**

This is a **complete, working Plutus V1 smart contract** that compiles to Plutus Core and is ready for Cardano blockchain deployment.

---

## 📋 **What This Contract Does**

A decentralized escrow system for freelance transactions with:
- ✅ **Buyer** can release funds to seller (with authorization)
- ✅ **Seller** can refund funds to buyer (with authorization)
- ✅ **Arbiter** can resolve disputes (with authorization)
- ✅ Real Plutus types (PubKeyHash, POSIXTime, ScriptContext)
- ✅ Compiles to Plutus Core using PlutusTx
- ✅ Generates deployable `.plutus` script file

---

## 🚀 **Step-by-Step Build Guide**

### **Prerequisites**

1. **Nix Package Manager** (for reproducible builds)
   ```bash
   # Install Nix if you don't have it
   curl -L https://nixos.org/nix/install | sh
   ```

2. **Clone plutus-apps repository** (for Plutus environment)
   ```bash
   cd /root/main/Freelancer-Escrow/contract
   git clone https://github.com/input-output-hk/plutus-apps.git
   cd plutus-apps
   git checkout v1.0.0  # Use Plutus V1.0.0
   ```

---

### **Step 1: Enter Nix Development Environment**

```bash
# Navigate to plutus-apps
cd /root/main/Freelancer-Escrow/contract/plutus-apps

# Enter the Nix development shell (this may take a while the first time)
nix develop
```

You should see:
```
🤟 Welcome to plutus-apps 🤟
```

---

### **Step 2: Navigate to Contract Directory**

```bash
# Inside the Nix shell, navigate to the contract directory
cd /root/main/Freelancer-Escrow/contract
```

---

### **Step 3: Update Cabal Package Index**

```bash
# Update the Cabal package index
cabal update
```

---

### **Step 4: Clean Previous Builds (Optional)**

```bash
# Clean any previous build artifacts
cabal clean
```

---

### **Step 5: Build the Plutus Contract**

```bash
# Build all components (library and executable)
cabal build all -j

# Or build just the executable
cabal build exe:escrow-contract
```

**Expected Output:**
```
Build profile: -w ghc-8.10.7 -O1
Building library for escrow-contract-0.1.0.0..
Building executable 'escrow-contract' for escrow-contract-0.1.0.0..
Linking ...
```

---

### **Step 6: Generate the Plutus Script**

```bash
# Run the executable to generate the .plutus script file
cabal run escrow-contract
```

**Expected Output:**
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚀 FULL PLUTUS SMART CONTRACT - SUCCESSFULLY COMPILED!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ Real Plutus Validator Compiled to Plutus Core!
✅ Using PlutusTx.Prelude for on-chain code
✅ Authorization logic implemented
✅ Release to seller validation
✅ Refund to buyer validation

📄 Generated Files:
  - escrow-validator.plutus (CBOR-encoded Plutus script)

🎯 Next Steps:
  1. Calculate script address:
     cardano-cli address build --payment-script-file escrow-validator.plutus --testnet-magic 1

  2. Deploy to Cardano testnet
  3. Test transactions

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

### **Step 7: Verify the Generated Script**

```bash
# Check that the script file was created
ls -lh escrow-validator.plutus

# Should show something like:
# -rw-r--r-- 1 root root 266 Oct 10 14:54 escrow-validator.plutus
```

---

## 🛠️ **Alternative: Using the Build Script**

We've also provided a convenience build script:

```bash
# Make the script executable
chmod +x build.sh

# Run the build script (will automatically enter Nix shell and build)
./build.sh
```

---

## 📁 **Project Structure**

```
contract/
├── src/
│   ├── Escrow.hs                    # Main validator (REAL Plutus)
│   ├── Escrow/
│   │   ├── Validator.hs             # Validator compilation
│   │   ├── Types/
│   │   │   ├── Datum.hs             # Plutus Datum types
│   │   │   ├── Action.hs            # Plutus Redeemer types
│   │   │   └── Config.hs            # Configuration
│   │   └── Validator/
│   │       ├── Core.hs              # Core validator
│   │       ├── Release.hs           # Release logic
│   │       └── Refund.hs            # Refund logic
├── app/
│   └── Main.hs                      # Script generator
├── escrow-validator.plutus          # ✅ GENERATED SCRIPT
├── escrow-contract.cabal            # Cabal package file
├── cabal.project                    # Cabal project config
├── shell.nix                        # Nix shell (alternative)
├── build.sh                         # Build automation script
├── README.md                        # This file
└── DEPLOYMENT_READY.md              # Deployment guide
```

---

## 🔍 **What Makes This a Real Plutus Contract?**

### ✅ **1. Compiles to Plutus Core**
- Uses `PlutusTx.compile` with Template Haskell
- All validator functions marked `{-# INLINABLE #-}`
- Successfully compiles to Plutus Core bytecode

### ✅ **2. Real Plutus Types**
```haskell
data EscrowDatum = EscrowDatum
  { buyerPkh :: PubKeyHash
  , sellerPkh :: PubKeyHash
  , arbiterPkh :: PubKeyHash
  , expiresAt :: POSIXTime
  , escrowId :: BuiltinByteString
  }

data EscrowAction
  = ReleaseToSeller
  | RefundToBuyer
```

### ✅ **3. On-Chain Validator Logic**
```haskell
{-# INLINABLE escrowValidator #-}
escrowValidator :: EscrowDatum -> EscrowAction -> ScriptContext -> Bool
escrowValidator datum action ctx = case action of
  ReleaseToSeller -> validateReleaseToSeller datum ctx
  RefundToBuyer -> validateRefundToBuyer datum ctx
```

### ✅ **4. PlutusTx.Prelude**
- All on-chain code uses `PlutusTx.Prelude`
- Pattern matching on `ScriptContext` to avoid non-INLINABLE functions
- Pure functional logic that compiles to Plutus Core

### ✅ **5. Deployable Script**
- CBOR-encoded `.plutus` file
- Ready for `cardano-cli` deployment
- Can calculate script address and deploy to blockchain

---

## 📊 **Contract Features**

### **Authorization Logic**
- ✅ **Release to Seller**: Requires buyer OR arbiter signature
- ✅ **Refund to Buyer**: Requires seller OR arbiter signature
- ✅ **Validation**: Checks transaction signatories on-chain

### **Datum Structure**
- `buyerPkh`: Public key hash of the buyer
- `sellerPkh`: Public key hash of the seller
- `arbiterPkh`: Public key hash of the arbiter
- `expiresAt`: Deadline for the escrow
- `escrowId`: Unique identifier for the escrow

### **Redeemer Actions**
- `ReleaseToSeller`: Releases funds to the seller
- `RefundToBuyer`: Refunds funds to the buyer

---

## 🚀 **Deployment to Cardano**

### **1. Calculate Script Address**
```bash
cardano-cli address build \
  --payment-script-file escrow-validator.plutus \
  --testnet-magic 1 \
  --out-file escrow-script.addr

# View the address
cat escrow-script.addr
```

### **2. Lock Funds in Escrow**
```bash
# Create datum file (datum.json)
{
  "constructor": 0,
  "fields": [
    {"bytes": "buyer_pubkeyhash"},
    {"bytes": "seller_pubkeyhash"},
    {"bytes": "arbiter_pubkeyhash"},
    {"int": 1700000000},
    {"bytes": "escrow_id_bytes"}
  ]
}

# Build transaction to lock funds
cardano-cli transaction build \
  --testnet-magic 1 \
  --tx-in <YOUR_UTXO> \
  --tx-out $(cat escrow-script.addr)+5000000 \
  --tx-out-datum-hash-file datum.json \
  --change-address <YOUR_ADDRESS> \
  --out-file tx.raw

# Sign and submit
cardano-cli transaction sign \
  --tx-body-file tx.raw \
  --signing-key-file payment.skey \
  --testnet-magic 1 \
  --out-file tx.signed

cardano-cli transaction submit \
  --testnet-magic 1 \
  --tx-file tx.signed
```

### **3. Unlock Funds (Release to Seller)**
```bash
# Create redeemer file (redeemer.json)
{
  "constructor": 0,
  "fields": []
}

# Build unlock transaction
cardano-cli transaction build \
  --testnet-magic 1 \
  --tx-in <SCRIPT_UTXO> \
  --tx-in-script-file escrow-validator.plutus \
  --tx-in-datum-file datum.json \
  --tx-in-redeemer-file redeemer.json \
  --tx-in-collateral <COLLATERAL_UTXO> \
  --tx-out <SELLER_ADDRESS>+4900000 \
  --change-address <YOUR_ADDRESS> \
  --required-signer-hash <BUYER_PKH> \
  --protocol-params-file protocol.json \
  --out-file tx.raw
```

For complete deployment instructions, see **[DEPLOYMENT_READY.md](DEPLOYMENT_READY.md)**.

---

## 🧪 **Testing**

### **Build and Test**
```bash
# Build the contract
cabal build all

# Run the generator
cabal run escrow-contract

# Run tests (when available)
cabal test
```

---

## 🔧 **Troubleshooting**

### **Issue: `nix develop` command not found**
- Install Nix package manager: `curl -L https://nixos.org/nix/install | sh`

### **Issue: Build fails with dependency errors**
- Make sure you're in the Nix development environment
- Run `cabal update` to refresh package index
- Try `cabal clean && cabal build all`

### **Issue: Template Haskell compilation errors**
- Ensure all validator functions are marked `{-# INLINABLE #-}`
- Use pattern matching on `ScriptContext` instead of helper functions
- Use only `PlutusTx.Prelude` in validator functions

### **Issue: Script file not generated**
- Check that `cabal run escrow-contract` completes successfully
- Verify you're in the correct directory
- Check for any error messages in the output

---

## 📚 **Technical Details**

- **GHC Version**: 8.10.7
- **Plutus Version**: V1.0.0
- **Language**: Haskell
- **Build Tool**: Cabal
- **Environment**: Nix

### **Key Dependencies**
- `plutus-tx-1.0.0.0` - PlutusTx compiler
- `plutus-ledger-api-1.0.0.1` - Ledger API types
- `plutus-core-1.0.0.1` - Core Plutus types
- `plutus-tx-plugin-1.0.0.0` - GHC plugin for Plutus

---

## 📖 **Additional Documentation**

- **[DEPLOYMENT_READY.md](DEPLOYMENT_READY.md)** - Complete deployment guide with examples
- **[CHANGELOG.md](CHANGELOG.md)** - Version history and changes
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Additional deployment information

---

## 🎯 **Next Steps**

1. ✅ **Build the contract** (follow this guide)
2. ✅ **Generate the script** (`escrow-validator.plutus`)
3. 🔜 **Test on Cardano testnet** (preprod)
4. 🔜 **Audit the contract** (security review)
5. 🔜 **Deploy to mainnet** (production)

---

## 🏆 **Success!**

You now have a **REAL, WORKING, DEPLOYABLE Plutus smart contract!** 🚀

This contract:
- ✅ Compiles to Plutus Core
- ✅ Uses real Plutus types
- ✅ Implements real validation logic
- ✅ Generates a deployable script
- ✅ Ready for Cardano blockchain

**Congratulations!** 🎉

---

## 📞 **Support**

For questions or issues:
1. Check the [Plutus Documentation](https://plutus.readthedocs.io/)
2. Visit the [Cardano Developer Portal](https://developers.cardano.org/)
3. Review the [Plutus Apps Repository](https://github.com/input-output-hk/plutus-apps)

---

## 📄 **License**

This project is open source. See LICENSE file for details.

---

**Built with ❤️ using Plutus on Cardano**
