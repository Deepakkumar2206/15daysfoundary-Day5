# Day 5 – Gas Reports & Optimization (Foundry)

This project demonstrates how to measure and optimize gas usage in Solidity smart contracts using **Foundry**.  
We compare a **SimpleStore (unoptimized)** contract vs. an **OptimizedStore (optimized)** contract and use Foundry’s **snapshot tool** to track gas savings.

## Prerequisites

Install **Foundry** (Forge, Cast, Anvil):

```shell
curl -L https://foundry.paradigm.xyz | bash

foundryup
```

## What is foundry.toml?

- Config file for Foundry
- Defines Solidity version, optimizer settings, and remappings

- Example:
```shell
[profile.default]
src = 'src'
out = 'out'
libs = ['lib']
optimizer = true
optimizer_runs = 200
```

## Contracts Explanation
1. SimpleStore.sol (Unoptimized)
- Stores items in a struct with string, uint, etc. in a non-packed way.
- Higher gas usage due to inefficient storage layout.

2. OptimizedStore.sol (Optimized)
- Struct is redesigned to pack variables tightly in 256-bit slots.
- Uses bytes32 instead of string for item name.
- Reduces storage costs → saves gas.

3. SimpleStoreGas.t.sol
- Tests gas consumption by calling addItem and purchaseItem.
- Used with forge test --gas-report.

4. StoreSnapshot.t.sol
- Compares gas usage between SimpleStore and OptimizedStore.
- You switch between the two versions by commenting/uncommenting:

```shell
// import "../src/SimpleStore.sol";
import "../src/OptimizedStore.sol";
```

## Build contracts

```shell
forge build
```

## Run Tests with Gas Report

```shell
forge test --gas-report
```
### This shows function-level gas usage.

## Taking Snapshots

### Step 1: Baseline Snapshot (Unoptimized)

#### First, use SimpleStore inside StoreSnapshot.t.sol:

```shell
// Step 1: use SimpleStore
import "../src/SimpleStore.sol";
// Step 2: switch to OptimizedStore
// import "../src/OptimizedStore.sol";
```

### Run Snapshot

```shell
forge snapshot
```

### Step 2: Compare After Optimization

#### Now switch to the optimized contract by editing StoreSnapshot.t.sol:

```shell
// Step 1: use SimpleStore
// import "../src/SimpleStore.sol";
// Step 2: switch to OptimizedStore
import "../src/OptimizedStore.sol";
```

### Run snapshot diff
```shell
forge snapshot --diff
```

### Example Results

#### Unoptimized (SimpleStore)
```shell
test_snapshot_addItem()       gas: 122123
test_snapshot_multipleItems() gas: 308976
test_snapshot_purchaseItem()  gas: 179318
```

#### Optimized (OptimizedStore)

```shell
test_snapshot_addItem()       gas: 96980   (-20%)
test_snapshot_multipleItems() gas: 237529  (-23%)
test_snapshot_purchaseItem()  gas: 132010  (-26%)
```

#### Overall gas saved: ~15%


## Checking for Further Optimizations with Geiger

### Foundry has a tool called Geiger that detects common gas optimization issues.
### We can run it on your contracts like this:
```shell
forge geiger src/SimpleStore.sol
forge geiger src/OptimizedStore.sol
```

- It analyzes the code for patterns that waste gas (e.g., storage writes, inefficient loops).
- Useful for spotting improvements beyond struct packing, such as using unchecked blocks, avoiding redundant SSTORE, etc.
- After optimization, if Geiger shows no issues, it means your contract is already efficient.

## End of the Project.



