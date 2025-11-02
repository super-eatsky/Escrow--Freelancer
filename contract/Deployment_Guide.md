# Freelancer Escrow – Complete Plutus Smart Contract Deployment Guide

A step-by-step guide to build, compile, deploy, and test your **Freelancer Escrow Smart Contract** on the **Cardano Preprod Testnet** using **Plutus V1**.

---

## **1. Prerequisites**

Before starting, ensure you have:

* 🧰 **Ubuntu / macOS / NixOS environment**
* 🧩 **Nix Package Manager**
* 🧠 **Basic knowledge of Plutus, Cardano CLI, and Cabal**
* 💾 Minimum **8 GB RAM** (recommended 16 GB)
* 🌐 Stable internet connection

---

## **2. Environment Setup**

### **Step 1: Install Nix**

```bash
curl -L https://nixos.org/nix/install | sh
. ~/.nix-profile/etc/profile.d/nix.sh
```

---

### **Step 2: Install Cardano CLI**

```bash
# Download and install Cardano CLI
wget https://github.com/IntersectMBO/cardano-cli/releases/download/cardano-cli-10.11.0.0/cardano-cli-10.11.0.0-linux.tar.gz
tar -xzf cardano-cli-10.11.0.0-linux.tar.gz
sudo mv cardano-cli /usr/local/bin/
```

Verify installation:

```bash
cardano-cli --version
```

---

### **Step 3: Clone the Plutus Environment**

```bash
mkdir -p ~/projects/Freelancer-Escrow/contract
cd ~/projects/Freelancer-Escrow/contract

# Clone Plutus Apps
git clone https://github.com/input-output-hk/plutus-apps.git
cd plutus-apps
git checkout v1.0.0
```

Enter the Nix environment:

```bash
nix develop
```

You should see:

```
🤟 Welcome to plutus-apps 🤟
```

---

## **3. Project Structure**

```
contract/
├── app/
│   └── Main.hs
├──plutus-apps
├── src/
│   ├── Escrow/
│   │   ├── Validator.hs
│   │   ├── Types.hs
│   │   └── Utils/
│   └── Escrow.hs
├── test/
│   └── Spec.hs
├── deploy.sh
├── test-contract.sh
├── escrow-contract.cabal
├── cabal.project
└── shell.nix
```

---

## **4. Configuration Files**

### **4.1 escrow-contract.cabal**

*(Dependency-resolved cabal file for Plutus Smart Contract)*

```cabal
cabal-version:      3.0
name:               escrow-contract
version:            0.1.0.0
description:        Freelancer Escrow Plutus Smart Contract
author:             Wolfderoeden
license:            MIT
build-type:         Simple
extra-source-files: README.md, CHANGELOG.md

library
    exposed-modules:
        Escrow
        Escrow.Validator
        Escrow.Types

    other-modules:
        Escrow.Validator.Core
        Escrow.Validator.Release
        Escrow.Validator.Refund
        Escrow.Types.Datum
        Escrow.Types.Action
        Escrow.Types.Config
        Escrow.Utils.Fees
        Escrow.Utils.Validation

    default-language: Haskell2010
    other-extensions:
        NoImplicitPrelude,
        OverloadedStrings,
        TemplateHaskell,
        DataKinds,
        DeriveGeneric,
        DeriveAnyClass,
        TypeApplications,
        ScopedTypeVariables,
        MultiParamTypeClasses,
        FlexibleInstances,
        FlexibleContexts

    build-depends:
        plutus-tx,
        plutus-tx-plugin,
        plutus-ledger-api,
        base,
        aeson,
        bytestring,
        text,
        containers,
        time,
        serialise,
        tasty,
        tasty-hunit,
        tasty-quickcheck,
        QuickCheck

    hs-source-dirs: src

executable escrow-contract
    main-is:          Main.hs
    other-modules:    Paths_escrow_contract
    default-language: Haskell2010
    other-extensions:
        OverloadedStrings,
        TemplateHaskell,
        DataKinds
    build-depends:
        base,
        escrow-contract,
        plutus-tx,
        plutus-ledger-api,
        aeson,
        aeson-pretty,
        bytestring,
        text,
        containers,
        time,
        serialise
    hs-source-dirs: app

test-suite escrow-contract-tests
    type: exitcode-stdio-1.0
    main-is: Spec.hs
    default-language: Haskell2010
    build-depends:
        base,
        escrow-contract,
        tasty,
        tasty-hunit,
        tasty-quickcheck,
        QuickCheck
    hs-source-dirs: test
```

---

### **4.2 cabal.project**

```cabal
repository iog
  url: https://input-output-hk.github.io/cardano-haskell-packages
  secure: True

packages: .

constraints:
  plutus-tx >= 1.0,
  plutus-ledger-api >= 1.0,
  aeson >= 2.0,
  bytestring >= 0.10,
  containers >= 0.6,
  serialise >= 0.2,
  text >= 1.2,
  time >= 1.9,
  tasty >= 1.4,
  tasty-hunit >= 0.10,
  tasty-quickcheck >= 0.10,
  QuickCheck >= 2.14

allow-newer: true
allow-older: true
```

---

### **4.3 shell.nix**

```nix
{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    ghc
    cabal-install
    haskell-language-server
    pkg-config
    zlib zlib.dev
    gmp gmp.dev
    libsodium libsodium.dev
    secp256k1
    git curl jq
    hlint ormolu
  ];

  shellHook = ''
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Freelancer Escrow - Plutus Development Environment"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "GHC version: $(ghc --version)"
    echo "Cabal version: $(cabal --version | head -1)"
    echo ""
    echo "Quick Commands:"
    echo "  cabal update"
    echo "  cabal build"
    echo "  cabal run escrow-contract"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  '';
}
```

---

### **4.4 app/Main.hs**

```haskell
{-# LANGUAGE OverloadedStrings #-}

module Main where

import Prelude
import qualified Data.ByteString.Lazy as BSL
import qualified Data.ByteString as BS
import Data.Aeson (object, (.=))
import Data.Aeson.Encode.Pretty (encodePretty)
import qualified Data.Text.Encoding as TE
import qualified Data.Text as T
import Codec.Serialise (serialise)
import Plutus.V1.Ledger.Scripts (Validator(..))
import Text.Printf (printf)

-- Hex encoding helper
hexEncode :: BS.ByteString -> T.Text
hexEncode = T.pack . concatMap (printf "%02x") . BS.unpack

-- Import your validator
import ContractName.Validator (validatorScript)

main :: IO ()
main = do
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStrLn "Building Plutus Smart Contract"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  
  let validator = validatorScript
      validatorCBOR = BSL.toStrict $ serialise validator
      scriptHex = hexEncode validatorCBOR
      
      scriptJSON = object
        [ "type" .= ("PlutusScriptV1" :: T.Text)
        , "description" .= ("Freelancer Escrow Smart Contract" :: T.Text)
        , "cborHex" .= scriptHex
        ]
  
  BSL.writeFile "escrow-contract.plutus" (encodePretty scriptJSON)
  
  putStrLn "Contract compiled successfully!"
  putStrLn "Generated: escrow-contract.plutus"
```

---

## **5. Build Process**

### **Step 1: Enter Nix Environment**

```bash
cd plutus-apps
nix develop
```

### **Step 2: Build Project**

```bash
cd ../
cabal update
cabal clean
cabal build all
cabal run escrow-contract
```

Verify generated file:

```bash
ls -la escrow-contract.plutus
head -5 escrow-contract.plutus
```

---

## **6. Deployment**

### **Step 1: Generate Payment Keys**

```bash
cardano-cli address key-gen \
  --verification-key-file payment.vkey \
  --signing-key-file payment.skey

cardano-cli address build \
  --payment-verification-key-file payment.vkey \
  --testnet-magic 1 \
  --out-file payment.addr

cat payment.addr
```

---

### **Step 2: Generate Script Address**

```bash
cardano-cli address build \
  --payment-script-file escrow-contract.plutus \
  --testnet-magic 1 \
  --out-file script.addr

cat script.addr
```

---

### **Step 3: Deployment Script – `deploy.sh`**

*(See full script in your original version — it’s preserved and production-ready)*

Make it executable:

```bash
chmod +x deploy.sh
```

Run deployment:

```bash
./deploy.sh
```

---

## **7. Testing the Contract**

### **Step 1: Create and Run Test Script**

```bash
chmod +x test-contract.sh
./test-contract.sh
```

---

## **8. Troubleshooting**

### **Common Fixes**

| Issue                | Fix                                                                                                              |
| -------------------- | ---------------------------------------------------------------------------------------------------------------- |
| Build errors         | `cabal clean && cabal update && cabal build all`                                                                 |
| Dependency conflicts | Lock Plutus versions in `cabal.project`                                                                          |
| “Insufficient funds” | Use testnet faucet: [https://testnets.cardano.org/en/tools/faucet](https://testnets.cardano.org/en/tools/faucet) |
| Failed transaction   | Check UTXOs with `cardano-cli query utxo --testnet-magic 1 --address $(cat payment.addr)`                        |

---

## **9. Deploy to Mainnet**

Change the network flag from `--testnet-magic 1` → `--mainnet`:

```bash
cardano-cli address build \
  --payment-script-file escrow-contract.plutus \
  --mainnet \
  --out-file script-mainnet.addr

cardano-cli transaction submit \
  --mainnet \
  --tx-file tx.signed
```

---

## ✅ **Complete Workflow Summary**

| Step                | Command                                                                 |     |
| ------------------- | ----------------------------------------------------------------------- | --- |
| 1️⃣ Setup Nix       | `curl -L [https://nixos.org/nix/install](https://nixos.org/nix/install) | sh` |
| 2️⃣ Enter Nix shell | `nix develop`                                                           |     |
| 3️⃣ Build contract  | `cabal build all && cabal run escrow-contract`                          |     |
| 4️⃣ Generate keys   | `cardano-cli address key-gen ...`                                       |     |
| 5️⃣ Deploy contract | `./deploy.sh`                                                           |     |
| 6️⃣ Test contract   | `./test-contract.sh`                                                    |     |
