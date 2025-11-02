# Freelancer-Escrow
Fiver on Cardano but better

# Concept:

All user profiles, gig data, messages, files (IPFS/Arweave), search, indexing, reputation, and dispute workflows live off-chain in your backend and DB.

The blockchain (Plutus) is used only for escrow UTxOs that lock buyer funds until an on-chain redeem transaction is submitted that satisfies the validator: either releaseToSeller (signed by buyer OR arbitrator) or refundToBuyer (timeout or buyer-signed refund). 

Dispute outcomes are decided off-chain by the marketplace/arbitration process; results are enforced on-chain by signed instructions submitted as transactions (no complex on-chain arbitration logic).

# Escrow sequence:

Buyer clicks Buy → backend prepares lock transaction:

Constructs transaction sending amount Lovelace to the escrow script address.

Includes metadata: {escrow_id, gig_id, buyer_pkhash, seller_pkhash, expires_at} (metadata is optional but useful).

Buyer signs and submits (or backend can prepare & ask buyer to sign).

Backend monitors chain until UTxO appears; sets escrows.state = LOCKED.

Seller delivers (uploads files to IPFS). Off-chain: seller marks deliverable ready, notifies buyer through app. (At this point buyer can't sign a refund)

Buyer accepts: buyer signs an off-chain release message (structured data) and submits a small on-chain transaction that consumes the escrow UTxO and pays seller (and fee to platform).

Alternatively, buyer sends a signed release message to backend; backend constructs and submits the redeem TX (backend acting as relayer) but requires buyer signature to prove consent.

If timeout passes without release, buyer can trigger refund redeem TX (signed by buyer) to recover funds.

If dispute opened, arbitrator or marketplace admin decides off-chain, produces an arbitrator signature authorizing release/refund; backend submits redeem TX with arbitrator signature.

Key: On-chain validator only checks signatures & timeout; it does not implement dispute logic.



# On-Chain (Plutus Validator)
The blockchain (Cardano smart contract) is deliberately minimal. It acts only as a secure escrow and enforces very limited rules:

Escrow Lock UTxO

Buyer sends ADA to the escrow script address.

Datum includes:
buyer_pkhash
seller_pkhash
expires_at (deadline)
optional escrow_id / gig_id for off-chain correlation
Redeem Transaction Rules

Release to Seller:
Requires signature of buyer OR arbiter.
Pays 98.5% to seller, 1.5% to platform treasury.

Refund to Buyer:
Allowed if expires_at has passed AND signed by buyer.
Or requires arbiter signature at any time.
Validator checks only: signatures, deadline, fee split.
No business logic (disputes, milestones, messages) is handled on-chain.

# Off-Chain (Backend, DB, Marketplace Layer)
All business workflows, user experience, and state tracking happen off-chain for speed, scalability, and flexibility:

User Profiles & Gigs
Marketplace accounts, portfolio, reputation, reviews.
Stored in DB.
Messaging & Files
Job descriptions, chat, attachments.
Files stored on IPFS/Arweave; DB stores hashes/links.

Escrow State Machine
States: CREATED → LOCKED → DELIVERED → RELEASED/REFUNDED → CLOSED.
Backend monitors chain for UTxOs and updates DB accordingly.

Search & Indexing
Fast filtering of gigs, reputation, history.
Implemented in DB/Elastic, not on-chain.
Disputes & Arbitration
Dispute resolution happens off-chain.
Arbiter decision is enforced on-chain only by signature in redeem transaction.

Notifications & UX
Email/push notifications when states change.
Reminders for expiring escrows, dispute updates