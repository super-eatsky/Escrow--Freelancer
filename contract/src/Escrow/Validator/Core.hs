{-# LANGUAGE NoImplicitPrelude #-}

module Escrow.Validator.Core where

import PlutusTx.Prelude
import Plutus.V1.Ledger.Contexts
import Escrow.Types.Datum
import Escrow.Types.Action
import Escrow.Validator.Release
import Escrow.Validator.Refund

-- | Main escrow validator - Real Plutus logic
{-# INLINABLE escrowValidator #-}
escrowValidator :: EscrowDatum -> EscrowAction -> ScriptContext -> Bool
escrowValidator datum action ctx = case action of
  ReleaseToSeller -> validateReleaseToSeller datum ctx
  RefundToBuyer -> validateRefundToBuyer datum ctx
