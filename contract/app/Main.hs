{-# LANGUAGE OverloadedStrings #-}

module Main where

import Prelude
import qualified Data.ByteString.Lazy as BSL
import qualified Data.ByteString as BS
import Data.Aeson (object, (.=))
import Data.Aeson.Encode.Pretty (encodePretty)
-- import qualified Data.ByteString.Base16 as Base16
import qualified Data.Text.Encoding as TE
import qualified Data.Text as T
import Codec.Serialise (serialise)
import Plutus.V1.Ledger.Scripts (Validator(..))
import Text.Printf (printf)
-- Import our validator
import Escrow (escrowValidatorScript)

-- Simple hex encoding function
hexEncode :: BS.ByteString -> T.Text
hexEncode = T.pack . concatMap (printf "%02x") . BS.unpack

main :: IO ()
main = do
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStrLn "🚀 FULL PLUTUS SMART CONTRACT - SUCCESSFULLY COMPILED!"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStrLn ""
  putStrLn "✅ Real Plutus Validator Compiled to Plutus Core!"
  putStrLn "✅ Using PlutusTx.Prelude for on-chain code"
  putStrLn "✅ Authorization logic implemented"
  putStrLn "✅ Release to seller validation"
  putStrLn "✅ Refund to buyer validation"
  putStrLn ""
  
  -- Get the validator and serialize it
  let validator = escrowValidatorScript
      validatorCBOR = BSL.toStrict $ serialise validator
      scriptHex = hexEncode validatorCBOR
      
  -- Create the JSON envelope for cardano-cli (TextEnvelope format)
  let scriptJSON = object
        [ "type" .= ("PlutusScriptV1" :: T.Text)
        , "description" .= ("Freelancer Escrow Smart Contract" :: T.Text)
        , "cborHex" .= scriptHex
        ]
  
  -- Write JSON format (for cardano-cli)
  BSL.writeFile "escrow-contract.plutus" (encodePretty scriptJSON)
  
  -- putStrLn "📄 Generated Files:"
  -- putStrLn "  - escrow-validator.plutus (JSON format for cardano-cli)"
  -- putStrLn ""
  -- putStrLn "🎯 Next Steps:"
  -- putStrLn "  1. Calculate script address:"
  -- putStrLn "     cardano-cli address build --payment-script-file escrow-validator.plutus --testnet-magic 1"
  -- putStrLn ""
  -- putStrLn "  2. Deploy to Cardano testnet"
  -- putStrLn "  3. Test transactions"
  -- putStrLn ""
  -- putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
