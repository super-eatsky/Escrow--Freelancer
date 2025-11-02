{-# LANGUAGE NoImplicitPrelude #-}

module Escrow.Validator.Refund where

import PlutusTx.Prelude
import Plutus.V1.Ledger.Contexts
import Escrow.Types.Datum

-- | Validate refund to buyer transaction - Real Plutus logic
{-# INLINABLE validateRefundToBuyer #-}
validateRefundToBuyer :: EscrowDatum -> ScriptContext -> Bool
validateRefundToBuyer datum ctx =
  let
    info = scriptContextTxInfo ctx
    signatories = txInfoSignatories info
    authorized = sellerPkh datum `elem` signatories || arbiterPkh datum `elem` signatories
  in authorized
