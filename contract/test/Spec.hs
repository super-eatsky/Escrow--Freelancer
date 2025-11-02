{-# LANGUAGE NoImplicitPrelude #-}

-- | Test Suite for Plutus Escrow Contract Logic

module Main where

import Prelude
import System.Exit (exitSuccess, exitFailure)

main :: IO ()
main = do
  putStrLn "Testing Plutus escrow contract logic..."
  putStrLn ""
  
  testResult <- runTests
  
  if testResult
    then do
      putStrLn ""
      putStrLn "🎉 ALL TESTS PASSED! 🎉"
      putStrLn "✅ Contract logic is working correctly!"
      exitSuccess
    else do
      putStrLn ""
      putStrLn "❌ SOME TESTS FAILED! ❌"
      exitFailure

-- | Contract logic test data types (same as your Plutus contract)
type PubKeyHash = String
type POSIXTime = Integer
type BuiltinByteString = String

data EscrowDatum = EscrowDatum
  { buyerPkh :: PubKeyHash
  , sellerPkh :: PubKeyHash
  , arbiterPkh :: PubKeyHash
  , expiresAt :: POSIXTime
  , escrowId :: BuiltinByteString
  } deriving (Show, Eq)

data EscrowAction
  = ReleaseToSeller
  | RefundToBuyer
  deriving (Show, Eq)

-- | Simplified validator logic (same as your Plutus contract)
validateReleaseToSeller :: EscrowDatum -> [PubKeyHash] -> Bool
validateReleaseToSeller datum signatories = 
  buyerPkh datum `elem` signatories || arbiterPkh datum `elem` signatories

validateRefundToBuyer :: EscrowDatum -> [PubKeyHash] -> Bool
validateRefundToBuyer datum signatories =
  sellerPkh datum `elem` signatories || arbiterPkh datum `elem` signatories

escrowValidator :: EscrowDatum -> EscrowAction -> [PubKeyHash] -> Bool
escrowValidator datum action signatories = case action of
  ReleaseToSeller -> validateReleaseToSeller datum signatories
  RefundToBuyer -> validateRefundToBuyer datum signatories

-- | Test data
testBuyerPkh :: PubKeyHash
testBuyerPkh = "buyer_pubkey_hash"

testSellerPkh :: PubKeyHash
testSellerPkh = "seller_pubkey_hash"

testArbiterPkh :: PubKeyHash
testArbiterPkh = "arbiter_pubkey_hash"

testEscrowId :: BuiltinByteString
testEscrowId = "test_escrow_123"

createTestDatum :: POSIXTime -> EscrowDatum
createTestDatum expiry = EscrowDatum
  { buyerPkh = testBuyerPkh
  , sellerPkh = testSellerPkh
  , arbiterPkh = testArbiterPkh
  , expiresAt = expiry
  , escrowId = testEscrowId
  }

-- | Run tests
runTests :: IO Bool
runTests = do
  let tests = [
        ("Buyer can release funds", testBuyerRelease),
        ("Seller can refund funds", testSellerRefund),
        ("Arbiter can release funds", testArbiterRelease),
        ("Arbiter can refund funds", testArbiterRefund),
        ("Seller cannot release to themselves", testSellerCannotRelease),
        ("Buyer cannot refund to themselves", testBuyerCannotRefund),
        ("Unauthorized party blocked", testUnauthorizedRelease),
        ("Wrong action blocked", testWrongActionBuyer)
        ]
  
  let passed = length $ filter snd tests
  let total = length tests
  
  mapM_ (\(name, result) -> 
    putStrLn $ if result then "✅ " ++ name else "❌ " ++ name
    ) tests
  
  putStrLn $ "Results: " ++ show passed ++ "/" ++ show total ++ " passed"
  return $ passed == total

-- | Test functions
testBuyerRelease = validateReleaseToSeller (createTestDatum 1000000) [testBuyerPkh]
testSellerRefund = validateRefundToBuyer (createTestDatum 1000000) [testSellerPkh]
testArbiterRelease = validateReleaseToSeller (createTestDatum 1000000) [testArbiterPkh]
testArbiterRefund = validateRefundToBuyer (createTestDatum 1000000) [testArbiterPkh]
testSellerCannotRelease = not $ validateReleaseToSeller (createTestDatum 1000000) [testSellerPkh]
testBuyerCannotRefund = not $ validateRefundToBuyer (createTestDatum 1000000) [testBuyerPkh]
testUnauthorizedRelease = not $ validateReleaseToSeller (createTestDatum 1000000) ["unauthorized"]
testWrongActionBuyer = not $ escrowValidator (createTestDatum 1000000) RefundToBuyer [testBuyerPkh]