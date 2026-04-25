import {
  BigInt,
  Bytes,
  store,
} from "@graphprotocol/graph-ts";

import {
  TransferSingle as TransferSingleEvent,
  TransferBatch  as TransferBatchEvent,
  ItemCrafted    as ItemCraftedEvent,
} from "../generated/GameItems/GameItems";

import {
  Deposit    as VaultDepositEvent,
  Withdraw   as VaultWithdrawEvent,
  Harvested  as HarvestedEvent,
} from "../generated/Vault/Vault";

import {
  Transfer,
  BatchTransfer,
  ItemCrafted,
  TokenBalance,
  Account,
  VaultDeposit,
  VaultWithdraw,
  VaultHarvest,
  VaultStats,
} from "../generated/schema";

// ────────────────────────────────────────────────────────────────────────────
// Helpers
// ────────────────────────────────────────────────────────────────────────────

function getOrCreateAccount(address: Bytes): Account {
  let id = address.toHexString();
  let account = Account.load(id);
  if (account == null) {
    account = new Account(id);
    account.address     = address;
    account.totalCrafts = BigInt.fromI32(0);
    account.save();
  }
  return account as Account;
}

function getOrCreateTokenBalance(account: Bytes, tokenId: BigInt): TokenBalance {
  let accountId = account.toHexString();
  let id = accountId + "-" + tokenId.toString();
  let tb = TokenBalance.load(id);
  if (tb == null) {
    tb = new TokenBalance(id);
    tb.account  = accountId;
    tb.tokenId  = tokenId;
    tb.balance  = BigInt.fromI32(0);
    tb.lastUpdatedBlock = BigInt.fromI32(0);
  }
  return tb as TokenBalance;
}

function applyTransfer(
  from: Bytes,
  to: Bytes,
  tokenId: BigInt,
  amount: BigInt,
  blockNumber: BigInt
): void {
  // Debit sender (skip for mint, i.e. from == zero address)
  if (from.toHexString() != "0x0000000000000000000000000000000000000000") {
    let fromBalance = getOrCreateTokenBalance(from, tokenId);
    fromBalance.balance = fromBalance.balance.minus(amount);
    fromBalance.lastUpdatedBlock = blockNumber;
    fromBalance.save();
  }
  // Credit receiver (skip for burn)
  if (to.toHexString() != "0x0000000000000000000000000000000000000000") {
    let toBalance = getOrCreateTokenBalance(to, tokenId);
    toBalance.balance = toBalance.balance.plus(amount);
    toBalance.lastUpdatedBlock = blockNumber;
    toBalance.save();
  }
}

function getOrCreateVaultStats(): VaultStats {
  let stats = VaultStats.load("global");
  if (stats == null) {
    stats = new VaultStats("global");
    stats.totalDeposited        = BigInt.fromI32(0);
    stats.totalWithdrawn        = BigInt.fromI32(0);
    stats.totalYieldHarvested   = BigInt.fromI32(0);
    stats.depositCount          = BigInt.fromI32(0);
    stats.withdrawCount         = BigInt.fromI32(0);
  }
  return stats as VaultStats;
}

// ────────────────────────────────────────────────────────────────────────────
// GameItems handlers
// ────────────────────────────────────────────────────────────────────────────

export function handleTransferSingle(event: TransferSingleEvent): void {
  // Persist event entity
  let entity = new Transfer(
    event.transaction.hash.toHexString() + "-" + event.logIndex.toString()
  );
  entity.operator        = event.params.operator;
  entity.from            = event.params.from;
  entity.to              = event.params.to;
  entity.tokenId         = event.params.id;
  entity.amount          = event.params.value;
  entity.blockNumber     = event.block.number;
  entity.blockTimestamp  = event.block.timestamp;
  entity.transactionHash = event.transaction.hash;
  entity.save();

  // Ensure accounts exist
  getOrCreateAccount(event.params.from);
  getOrCreateAccount(event.params.to);

  // Update balances
  applyTransfer(
    event.params.from,
    event.params.to,
    event.params.id,
    event.params.value,
    event.block.number
  );
}

export function handleTransferBatch(event: TransferBatchEvent): void {
  let entity = new BatchTransfer(
    event.transaction.hash.toHexString() + "-" + event.logIndex.toString()
  );
  entity.operator        = event.params.operator;
  entity.from            = event.params.from;
  entity.to              = event.params.to;
  entity.tokenIds        = event.params.ids;
  entity.amounts         = event.params.values;
  entity.blockNumber     = event.block.number;
  entity.blockTimestamp  = event.block.timestamp;
  entity.transactionHash = event.transaction.hash;
  entity.save();

  getOrCreateAccount(event.params.from);
  getOrCreateAccount(event.params.to);

  let ids    = event.params.ids;
  let values = event.params.values;
  for (let i = 0; i < ids.length; i++) {
    applyTransfer(
      event.params.from,
      event.params.to,
      ids[i],
      values[i],
      event.block.number
    );
  }
}

export function handleItemCrafted(event: ItemCraftedEvent): void {
  let entity = new ItemCrafted(
    event.transaction.hash.toHexString() + "-" + event.logIndex.toString()
  );
  entity.crafter         = event.params.crafter;
  entity.itemId          = event.params.itemId;
  entity.blockNumber     = event.block.number;
  entity.blockTimestamp  = event.block.timestamp;
  entity.transactionHash = event.transaction.hash;
  entity.save();

  // Increment craft count on account
  let account = getOrCreateAccount(event.params.crafter);
  account.totalCrafts = account.totalCrafts.plus(BigInt.fromI32(1));
  account.save();
}

// ────────────────────────────────────────────────────────────────────────────
// Vault handlers
// ────────────────────────────────────────────────────────────────────────────

export function handleVaultDeposit(event: VaultDepositEvent): void {
  let entity = new VaultDeposit(
    event.transaction.hash.toHexString() + "-" + event.logIndex.toString()
  );
  entity.sender          = event.params.sender;
  entity.receiver        = event.params.owner;
  entity.assets          = event.params.assets;
  entity.shares          = event.params.shares;
  entity.blockNumber     = event.block.number;
  entity.blockTimestamp  = event.block.timestamp;
  entity.transactionHash = event.transaction.hash;
  entity.save();

  let stats = getOrCreateVaultStats();
  stats.totalDeposited = stats.totalDeposited.plus(event.params.assets);
  stats.depositCount   = stats.depositCount.plus(BigInt.fromI32(1));
  stats.save();
}

export function handleVaultWithdraw(event: VaultWithdrawEvent): void {
  let entity = new VaultWithdraw(
    event.transaction.hash.toHexString() + "-" + event.logIndex.toString()
  );
  entity.sender          = event.params.sender;
  entity.receiver        = event.params.receiver;
  entity.owner           = event.params.owner;
  entity.assets          = event.params.assets;
  entity.shares          = event.params.shares;
  entity.blockNumber     = event.block.number;
  entity.blockTimestamp  = event.block.timestamp;
  entity.transactionHash = event.transaction.hash;
  entity.save();

  let stats = getOrCreateVaultStats();
  stats.totalWithdrawn = stats.totalWithdrawn.plus(event.params.assets);
  stats.withdrawCount  = stats.withdrawCount.plus(BigInt.fromI32(1));
  stats.save();
}

export function handleHarvested(event: HarvestedEvent): void {
  let entity = new VaultHarvest(
    event.transaction.hash.toHexString() + "-" + event.logIndex.toString()
  );
  entity.harvester       = event.params.harvester;
  entity.yieldAmount     = event.params.yieldAmount;
  entity.blockNumber     = event.block.number;
  entity.blockTimestamp  = event.block.timestamp;
  entity.transactionHash = event.transaction.hash;
  entity.save();

  let stats = getOrCreateVaultStats();
  stats.totalYieldHarvested = stats.totalYieldHarvested.plus(event.params.yieldAmount);
  stats.save();
}
