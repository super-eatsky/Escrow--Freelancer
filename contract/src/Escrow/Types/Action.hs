{-# LANGUAGE NoImplicitPrelude #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE MultiParamTypeClasses #-}

module Escrow.Types.Action where

import Prelude (Show)
import PlutusTx
import PlutusTx.Prelude
import GHC.Generics (Generic)

-- | Real Plutus Redeemer Actions
data EscrowAction
  = ReleaseToSeller
  | RefundToBuyer
  deriving (Show, Generic)

-- | Make action instances for Plutus
makeLift ''EscrowAction
unstableMakeIsData ''EscrowAction
