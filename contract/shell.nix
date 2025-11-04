{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    # Haskell toolchain
    ghc
    cabal-install
    haskell-language-server
    
    # System libraries required for Plutus
    pkg-config
    zlib
    zlib.dev
    gmp
    gmp.dev
    libsodium
    libsodium.dev
    secp256k1
    
    # Cardano tools (if available)
    # cardano-cli
    
    # Build tools
    git
    curl
    jq
    
    # Optional: debugging tools
    hlint
    ormolu
  ];

  # Environment setup
  shellHook = ''
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🚀 Freelancer Escrow - Plutus Development Environment"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "✅ GHC version: $(ghc --version)"
    echo "✅ Cabal version: $(cabal --version | head -1)"
    echo "✅ System libraries configured"
    echo ""
    echo "📋 Quick Start Commands:"
    echo "  1. Update dependencies:  cabal update"
    echo "  2. Build project:        cabal build"
    echo "  3. Run validator:        cabal run escrow-contract"
    echo "  4. Run tests:            cabal test"
    echo ""
    echo "🎯 Build the complete Plutus contract:"
    echo "  cabal clean && cabal build all && cabal run escrow-contract"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Configure cabal to use IOG repository
    export CABAL_CONFIG="$PWD/cabal.project"
    
    # Set library paths
    export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [
      pkgs.zlib
      pkgs.gmp
      pkgs.libsodium
      pkgs.secp256k1
    ]}:$LD_LIBRARY_PATH"
    
    export PKG_CONFIG_PATH="${pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" [
      pkgs.zlib
      pkgs.gmp
      pkgs.libsodium
      pkgs.secp256k1
    ]}:$PKG_CONFIG_PATH"
  '';
}

