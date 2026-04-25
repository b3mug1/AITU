# The Graph: Decentralised Indexing vs Traditional Backend Approaches

## Traditional Backend Indexing

In a conventional Web2 + blockchain hybrid architecture, a developer runs a centralised backend that listens to blockchain events via `eth_getLogs` (or a provider like Alchemy/Infura), parses them, and stores the results in a PostgreSQL or MongoDB database.  A REST or GraphQL API layer then serves this data to the frontend.

This works but has serious drawbacks:

| Concern | Traditional Backend | The Graph |
|---|---|---|
| **Single point of failure** | Yes — if the server goes down, the app goes down | No — queries are served by a decentralised indexer network |
| **Censorship resistance** | Low — operator can censor or modify data | High — data is derived deterministically from on-chain events |
| **Trust** | Users must trust the backend | Users can verify data against the contract source |
| **Cost** | Server + DB infrastructure (~$100–$1,000/month) | Query fees paid in GRT; no servers to manage |
| **Scalability** | Manual horizontal scaling | Protocol-level scaling via more indexers |
| **Maintenance** | Developer must keep the indexer in sync manually | Subgraph mappings are versioned and deterministic |

## How The Graph Decentralises Indexing

The Graph is a decentralised protocol where independent **Indexers** stake GRT (the protocol token) and run Graph Nodes that index subgraphs.  When a user (or a DApp) queries a subgraph, the query is routed to an indexer who charges a small GRT fee.  The data returned is guaranteed to match the on-chain state described by the subgraph mappings — any indexer that serves wrong data is slashed.

Key components:

- **Subgraph Manifest** (`subgraph.yaml`): Declares which contracts to watch, which events to handle, and which mapping file to use.
- **Schema** (`schema.graphql`): Defines the entities (data models) that will be stored and queried.
- **Mappings** (`mapping.ts`, compiled to WASM): AssemblyScript handlers that transform raw EVM event data into entity fields, deterministically.
- **Graph Node**: Indexes the subgraph by replaying all relevant events from genesis, executing the mapping functions in a sandboxed WASM runtime.
- **Indexers**: Nodes that run Graph Nodes, index subgraphs, and serve queries in exchange for GRT rewards.
- **Curators**: Signal GRT on high-quality subgraphs, directing indexers towards them.
- **Delegators**: Stake GRT to indexers to earn a share of query fees without running infrastructure.

## Determinism and Verifiability

Because mapping functions are pure (no external calls, deterministic output for a given input event), any party can independently replay all events and arrive at the same entity state.  A user who distrusts an indexer's response can run their own Graph Node and verify the result — a guarantee no centralised API can offer.

## Practical Impact

The Graph hosts thousands of production subgraphs for Uniswap, Aave, Compound, ENS, and others.  Uniswap's frontend queries The Graph to show historical trade data, pool liquidity, and price charts — data that would be prohibitively expensive to compute on-chain in real time.  Replacing this with a centralised backend would introduce the same trust and availability risks that DeFi was designed to eliminate.

## Local vs Hosted Deployment

For development, a Graph Node can be run locally via Docker.  For production, subgraphs can be published to The Graph's decentralised network via **Subgraph Studio** (https://thegraph.com/studio/) or hosted on a self-managed Graph Node.  The configuration files in this repository (`subgraph.yaml`, `schema.graphql`, `src/mapping.ts`) are ready to deploy with:

```bash
graph codegen && graph build
graph deploy --studio <subgraph-name>
```

If live testnet deployment is not available, the subgraph can be tested locally:

```bash
# Start a local Graph Node (requires Docker)
git clone https://github.com/graphprotocol/graph-node
docker-compose up

# Deploy locally
graph create --node http://localhost:8020/ assignment3/gameitems
graph deploy --node http://localhost:8020/ --ipfs http://localhost:5001 assignment3/gameitems
```
