// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
// Step 1: run with SimpleStore
import "../src/SimpleStore.sol";
// Step 2: then switch to OptimizedStore
// import "../src/OptimizedStore.sol";

contract StoreSnapshotTest is Test {
    // Step 1: use SimpleStore
    SimpleStore public store;
    // Step 2: switch to OptimizedStore
    // OptimizedStore public store;

    function setUp() public {
        store = new SimpleStore();
        // store = new OptimizedStore();
    }

    function test_snapshot_addItem() public {
        store.addItem("Apple", 1 ether, 100);
    }

    function test_snapshot_purchaseItem() public {
        store.addItem("Apple", 1 ether, 100);
        store.purchaseItem{value: 1 ether}(0, 1);
    }

    function test_snapshot_multipleItems() public {
        store.addItem("Apple", 1 ether, 100);
        store.addItem("Banana", 0.5 ether, 200);
        store.addItem("Cherry", 2 ether, 50);
    }
}

