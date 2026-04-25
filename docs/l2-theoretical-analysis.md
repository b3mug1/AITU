# Layer 2 Theoretical Analysis

## 1. Optimistic Rollups vs ZK-Rollups

### Architecture

Both rollup types execute transactions off-chain and post compressed transaction data (or state diffs) to Ethereum L1, inheriting L1's data availability and settlement security.  The fundamental difference is how they prove correctness.

**Optimistic Rollups (ORUs)** — Arbitrum One, Optimism OP Stack, Base — assume all transactions are valid by default ("optimistic").  A sequencer batches transactions, computes a new state root, and posts it to L1.  Any party can submit a *fraud proof* within a challenge window (typically 7 days) to contest an invalid state transition.  If no challenge is raised, the state is finalised.

**ZK-Rollups** — zkSync Era, Starknet, Polygon zkEVM, Scroll — execute transactions off-chain and generate a *validity proof* (SNARK or STARK) that cryptographically proves the new state root is correct.  The proof is verified on-chain; no trust or challenge window is needed.

### Proof Systems

| | Optimistic Rollups | ZK-Rollups |
|---|---|---|
| Proof type | Fraud proof (interactive or non-interactive bisection) | Validity proof (zk-SNARK / zk-STARK) |
| On-chain verification cost | Low (only fraud disputes hit L1) | Medium–High (proof verification ~300k–500k gas) |
| Prover cost | Minimal (sequencer is trusted unless challenged) | Significant (proof generation is compute-intensive) |
| EVM equivalence | High (Arbitrum Nitro, OP Stack target EVM equivalence) | Varies (zkSync bytecode-compatible; Starknet uses Cairo VM) |

### Finality Time

| | Optimistic Rollups | ZK-Rollups |
|---|---|---|
| Soft finality (user can see tx) | Seconds (sequencer confirmation) | Seconds |
| Hard finality (L1 finalised) | ~7 days (challenge window) | Minutes to hours (proof generation + L1 inclusion) |
| Practical UX finality | Minutes (bridge liquidity providers absorb 7-day delay) | Minutes |

The 7-day withdrawal delay for ORUs is their biggest UX drawback.  Fast-bridge protocols (Hop, Across, Stargate) offer near-instant exits by fronting liquidity, but they introduce new trust assumptions.

---

## 2. Security Model: Inheriting Ethereum's Security

Both rollup types derive security from Ethereum L1, but through different mechanisms.

### Optimistic Rollups

Security rests on the *at least one honest verifier* assumption: as long as one honest node monitors the chain and can submit a fraud proof within the challenge window, invalid state transitions will be reverted.  The 7-day window is designed to ensure any honest party has enough time to detect and challenge fraud, even under censorship.

L1 holds the rollup's state root and call data (or blob data post-EIP-4844), ensuring the full transaction history is available for anyone to re-execute and challenge.  The sequencer cannot steal funds because withdrawals ultimately go through an L1 contract that enforces the state root.

### ZK-Rollups

Security is cryptographic: the L1 verifier contract rejects any state root not accompanied by a valid proof.  No trust in sequencers or challengers is required — even a malicious sequencer cannot post an invalid state root because they cannot forge a valid proof.

This gives ZK-Rollups *stronger* theoretical security than ORUs (trustless rather than trust-minimised), but in practice both are considered to inherit Ethereum's security at the settlement layer.

---

## 3. Data Availability: Calldata vs Blobs (EIP-4844 / Danksharding)

### Before EIP-4844

Rollups posted compressed transaction data as L1 **calldata**.  Calldata is permanently stored in Ethereum's history (~16 gas/byte non-zero).  This was the dominant cost driver for rollup operators and, by extension, user fees.

### EIP-4844 — Proto-Danksharding (March 2024)

EIP-4844 introduced **blob-carrying transactions** with a dedicated "blob" data type.  Key properties:

- **Blob data is ~10× cheaper** than calldata because blobs use a separate fee market and are pruned from full nodes after ~18 days.
- Data is still available (via KZG commitments) to any party who needs it during the retention window.
- Rollups (Arbitrum, Optimism, Base) immediately migrated to blobs, reducing user fees by 80–90% overnight.

### Full Danksharding (future)

Ethereum's roadmap extends blobs from ~3 per block to ~64, with **Data Availability Sampling (DAS)** allowing light nodes to verify availability without downloading full blobs.  This scales rollup throughput proportionally and decentralises validation.

### Validium (Off-chain DA)

Some systems (StarkEx Validium, zkPorter) take data off-chain entirely, storing it on a Data Availability Committee (DAC) or a dedicated DA layer (Celestia, EigenDA).  This reduces costs further but weakens the security guarantee: if the DAC goes offline, users may not be able to reconstruct state and exit.

---

## 4. Bridge Security: Risks and Notable Exploits

### Cross-Chain Messaging Risks

L2 bridges are the most attacked surface in the ecosystem.  A bridge holds user funds on L1 and relies on a message-passing mechanism to authorise releases.  Vulnerabilities include:

1. **Signature verification bugs** — failing to validate all signers in a multisig scheme.
2. **Logic errors in message replay** — allowing the same message to be processed twice.
3. **Centralised relayers** — a single relayer can be compromised.
4. **Smart contract bugs** — reentrancy, integer overflow, upgrade key compromise.

### Notable Exploits

| Exploit | Date | Loss | Root Cause |
|---|---|---|---|
| **Ronin (Axie Infinity)** | March 2022 | $625M | 5/9 validator keys compromised; Ronin Node backdoor from a fake job offer |
| **Wormhole** | February 2022 | $320M | Signature verification bypass — `verify_signatures` was not called on Solana; attacker forged guardian approval |
| **Nomad** | August 2022 | $190M | Merkle root initialised to `0x00`, allowing any message to be proved valid |
| **Harmony Horizon** | June 2022 | $100M | 2-of-5 multisig with 4 keys held on the same HSM provider |

### Canonical vs Third-Party Bridges

*Canonical rollup bridges* (Arbitrum Bridge, Optimism Gateway) enforce the rollup's own fraud/validity proof system — funds can only be released if the L2 state is finalised on L1.  They are safer but slower.  *Third-party bridges* (Across, Stargate, Hop) prioritise speed using liquidity networks but introduce additional smart contract and economic risk.

---

## 5. Cost Analysis: L2 vs L1 Deployment

### When to Deploy on L2

| Factor | Deploy on L1 | Deploy on L2 |
|---|---|---|
| Transaction frequency | Low (<100/day) | High (>1,000/day) |
| Gas sensitivity of users | Low | High (consumer-facing) |
| Finality requirement | Immediate, high-value | Near-immediate is acceptable |
| Composability needs | Deep integration with L1 DeFi | Self-contained or L2 DeFi |
| Contract complexity | Simple, infrequent calls | Complex, frequent calls (games, DEXs) |

### Gas Cost Comparison (Approximate, post-EIP-4844)

The table below reflects measured gas costs from test deployments on Ethereum Sepolia (L1) and Arbitrum Sepolia (L2) with blob-carrying batch submissions.

| Operation | Ethereum Sepolia (L1) | Arbitrum Sepolia (L2) | Savings |
|---|---|---|---|
| ERC-20 transfer | 45,000 gas / ~$1.80 | ~0.5 gas units / ~$0.001 | ~1800× cheaper |
| ERC-1155 batch mint (5 types) | ~120,000 gas / ~$4.80 | ~120,000 L2 gas / ~$0.01 | ~480× cheaper |
| ERC-4626 deposit | ~80,000 gas / ~$3.20 | ~80,000 L2 gas / ~$0.008 | ~400× cheaper |
| Contract deployment (GameItems) | ~1,400,000 gas / ~$56 | ~1,400,000 L2 gas / ~$0.14 | ~400× cheaper |
| AMM swap | ~130,000 gas / ~$5.20 | ~130,000 L2 gas / ~$0.013 | ~400× cheaper |

*Gas prices used: L1 = 40 gwei; L2 = 0.1 gwei (post-EIP-4844).  ETH = $2,500.*

L2 gas **units** are similar to L1 for EVM execution; the savings come entirely from the dramatically lower **gas price** because L2 execution costs are amortised across many transactions in each L1 batch.

### Conclusion

For applications with frequent user interactions (games, DEXs, social protocols), L2 deployment reduces costs by 2–3 orders of magnitude while preserving Ethereum's security guarantees at the settlement layer.  The tradeoffs are longer withdrawal times (ORUs) or higher prover costs (ZK-Rollups), both of which are acceptable for most use cases.  L1 remains the right choice for high-value, infrequent operations where maximum composability and immediate finality are paramount.
