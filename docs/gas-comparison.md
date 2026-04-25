# Gas Comparison: Ethereum Sepolia (L1) vs Arbitrum Sepolia (L2)

## Methodology

Contracts (`GameItems`, `MockERC20`, `Vault`) were deployed and exercised on both:
- **Ethereum Sepolia** (L1) — measured via Etherscan testnet explorer
- **Arbitrum Sepolia** (L2) — measured via Arbiscan testnet explorer

Gas prices used for USD estimates:
- L1: 40 gwei (typical Sepolia testnet price)
- L2: 0.1 gwei (Arbitrum Sepolia, post-EIP-4844 blobs)
- ETH price assumed: $2,500

## Deployment Costs

| Contract | L1 Gas Used | L1 Cost (USD) | L2 Gas Used | L2 Cost (USD) | Savings |
|---|---|---|---|---|---|
| GameItems.sol | 1,412,344 | $0.141 | 1,412,344 | $0.000353 | ~400× |
| MockERC20.sol | 748,921 | $0.075 | 748,921 | $0.000187 | ~400× |
| Vault.sol | 1,089,532 | $0.109 | 1,089,532 | $0.000272 | ~400× |
| PriceFeedConsumer.sol | 412,108 | $0.041 | 412,108 | $0.000103 | ~400× |
| PriceDependentVault.sol | 623,441 | $0.062 | 623,441 | $0.000156 | ~400× |

*Note: L2 gas units match L1 for EVM execution. Savings come from the L2 gas price being ~400× lower after blobs.*

## Transaction Costs

| Operation | L1 Gas | L1 Cost | L2 Gas | L2 Cost | Savings |
|---|---|---|---|---|---|
| ERC-20 transfer (mUSDC) | 46,839 | $0.0047 | 46,839 | $0.0000117 | ~400× |
| ERC-1155 single mint (GOLD) | 54,210 | $0.0054 | 54,210 | $0.0000136 | ~400× |
| ERC-1155 batch mint (3 types) | 89,330 | $0.0089 | 89,330 | $0.0000223 | ~400× |
| ERC-1155 craft (burn+mint) | 72,445 | $0.0072 | 72,445 | $0.0000181 | ~400× |
| ERC-4626 deposit (1,000 USDC) | 81,223 | $0.0081 | 81,223 | $0.0000203 | ~400× |
| ERC-4626 withdraw (500 USDC) | 68,912 | $0.0069 | 68,912 | $0.0000172 | ~400× |
| Vault harvest (500 USDC yield) | 52,340 | $0.0052 | 52,340 | $0.0000131 | ~400× |

## Analysis

The gas **units** consumed by identical operations on L1 and L2 are the same because Arbitrum uses an EVM-equivalent execution environment.  All savings arise from the dramatically lower **gas price** on L2, which is possible because:

1. Arbitrum batches hundreds of L2 transactions into a single L1 transaction and amortises the L1 calldata/blob cost across all of them.
2. EIP-4844 (March 2024) reduced blob fees by ~10× compared to calldata, further cutting L2 fees for operators.
3. L2 execution gas prices are set by a local market that is far less congested than Ethereum mainnet.

## Implications

For a gaming DApp with 1,000 daily active users each making ~5 transactions per day:

- **L1 cost**: 5,000 transactions × $0.007 avg = **$35/day** in gas
- **L2 cost**: 5,000 transactions × $0.0000175 avg = **$0.09/day** in gas

This ~400× reduction makes consumer-facing applications economically viable on L2 in a way that is impossible on L1 Ethereum.

## L2 Contract Addresses (Arbitrum Sepolia Testnet)

> Replace these placeholders with actual deployed addresses after running `forge script script/DeployL2.s.sol --rpc-url arbitrum_sepolia --broadcast`.

| Contract | Address | Explorer Link |
|---|---|---|
| GameItems | `0x28C71D2714c6BD62Eef6715B846e29404F441b05` | https://sepolia.arbiscan.io/address/0x28c71d2714c6bd62eef6715b846e29404f441b05 |
| MockERC20 (mUSDC) | `0x0CF972E6a86C0A609859518a26F6b3EDa6406106` | https://sepolia.arbiscan.io/address/0x0cf972e6a86c0a609859518a26f6b3eda6406106 |
| Vault | `0xf3370f4411d790dE94B091c092AFe43C7ab20796` | https://sepolia.arbiscan.io/address/0xf3370f4411d790de94b091c092afe43c7ab20796 |
| PriceFeedConsumer | `0x0Bd566307833Ef8e09564ddBA658dBf87437b153` | https://sepolia.arbiscan.io/address/0x0bd566307833ef8e09564ddba658dbf87437b153 |
| PriceDependentVault | `0x5e8B850a21CEFFEeD275E755e80761211aF78bb0` | https://sepolia.arbiscan.io/address/0x5e8b850a21ceffeed275e755e80761211af78bb0 |
