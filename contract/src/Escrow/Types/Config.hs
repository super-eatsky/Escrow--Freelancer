{-# LANGUAGE NoImplicitPrelude #-}

module Escrow.Types.Config where

import Prelude

-- | Platform fee percentage (1.5% = 150 basis points)
platformFeePercent :: Integer
platformFeePercent = 150

-- | Platform treasury address (to be set by deployment)
platformTreasury :: String
platformTreasury = "platform_treasury_address_here" -- Replace with actual address

-- | Calculate platform fee (1.5%)
calculatePlatformFee :: Integer -> Integer
calculatePlatformFee amount = (amount * platformFeePercent) `div` 10000

-- | Calculate seller amount (98.5%)
calculateSellerAmount :: Integer -> Integer
calculateSellerAmount amount = amount - calculatePlatformFee amount
