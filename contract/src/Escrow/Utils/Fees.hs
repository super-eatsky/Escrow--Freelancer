{-# LANGUAGE NoImplicitPrelude #-}

module Escrow.Utils.Fees where

import Prelude
import Escrow.Types.Config

-- | Calculate platform fee for a given amount
calculatePlatformFeeForAmount :: Integer -> Integer
calculatePlatformFeeForAmount amount = calculatePlatformFee amount

-- | Calculate seller amount for a given total amount
calculateSellerAmountForTotal :: Integer -> Integer
calculateSellerAmountForTotal amount = calculateSellerAmount amount

-- | Calculate fee breakdown for display
feeBreakdown :: Integer -> (Integer, Integer, Integer)
feeBreakdown totalAmount = 
  let
    platformFee = calculatePlatformFee totalAmount
    sellerAmount = calculateSellerAmount totalAmount
  in
    (totalAmount, sellerAmount, platformFee)

-- | Validate fee structure
validateFeeStructure :: Integer -> Integer -> Integer -> Bool
validateFeeStructure totalAmount sellerAmount platformFee =
  let
    expectedPlatformFee = calculatePlatformFee totalAmount
    expectedSellerAmount = calculateSellerAmount totalAmount
  in
    platformFee == expectedPlatformFee && sellerAmount == expectedSellerAmount
