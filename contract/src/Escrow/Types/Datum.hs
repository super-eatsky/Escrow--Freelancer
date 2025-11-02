{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE MultiParamTypeClasses #-}

module Escrow.Types.Datum where

import Prelude (Show)
import PlutusTx
import PlutusTx.Prelude
import Plutus.V1.Ledger.Api (PubKeyHash, POSIXTime)
import GHC.Generics (Generic)

-- | Real Plutus Escrow Datum with proper Plutus types
data EscrowDatum = EscrowDatum
  { buyerPkh :: PubKeyHash
  , sellerPkh :: PubKeyHash
  , arbiterPkh :: PubKeyHash
  , expiresAt :: POSIXTime
  , escrowId :: BuiltinByteString
  } deriving (Show, Generic)

-- | Make datum instances for Plutus
makeLift ''EscrowDatum
unstableMakeIsData ''EscrowDatum
