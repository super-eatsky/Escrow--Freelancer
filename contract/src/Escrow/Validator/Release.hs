{-# LANGUAGE NoImplicitPrelude #-}

module Escrow.Validator.Release where

import PlutusTx.Prelude
import Plutus.V1.Ledger.Contexts
import Plutus.V1.Ledger.Value
import Escrow.Types.Datum

-- | Validate release to seller transaction - Real Plutus logic
{-# INLINABLE validateReleaseToSeller #-}
validateReleaseToSeller :: EscrowDatum -> ScriptContext -> Bool
validateReleaseToSeller datum ctx = 
  let
    info = scriptContextTxInfo ctx
    signatories = txInfoSignatories info
    authorized = buyerPkh datum `elem` signatories || arbiterPkh datum `elem` signatories
  in authorized
