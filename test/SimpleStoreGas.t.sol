// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "forge-std/console.sol";
import "../src/SimpleStore.sol";

contract SimpleStoreGasTest is Test {
    SimpleStore public store;
    address public owner = address(0x1);
    address public user1 = address(0x2);
    address public user2 = address(0x3);

    function setUp() public {
        vm.prank(owner);
        store = new SimpleStore();
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
    }

    function test_gas_addItem() public {
        vm.prank(owner);
        uint256 beforeGas = gasleft();
        store.addItem("Apple", 1 ether, 100);
        uint256 used = beforeGas - gasleft();
        console.log("Gas used for addItem:", used);
    }

    function test_gas_multiplePurchases() public {
        vm.prank(owner);
        store.addItem("Apple", 1 ether, 100);

        vm.prank(user1);
        uint256 g = gasleft();
        store.purchaseItem{value: 1 ether}(0, 1);
        uint256 first = g - gasleft();

        vm.prank(user2);
        g = gasleft();
        store.purchaseItem{value: 1 ether}(0, 1);
        uint256 second = g - gasleft();

        console.log("First purchase gas:", first);
        console.log("Second purchase gas:", second);
        console.log("Difference:", int256(first) - int256(second));
    }
}
