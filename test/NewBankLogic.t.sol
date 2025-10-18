// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {Bank} from "../src/Bank.sol";

contract NewBankLogicTest is Test {
    Bank public bank;
    address public user1 = address(0x1001);
    address public user2 = address(0x1002);
    address public user3 = address(0x1003);
    
    // HEAD constant from the contract
    address constant HEAD = address(0);

    function setUp() public {
        bank = new Bank();
    }

    function testBasicDeposit() public {
        console.log("=== Testing Basic Deposit ===");
        
        vm.deal(user1, 1 ether);
        vm.prank(user1);
        bank.deposit{value: 0.5 ether}();
        
        assertEq(bank._balances(user1), 0.5 ether);
        assertEq(bank.getTotalUsers(), 1);
        
        (address[] memory users, uint256[] memory balances) = bank.getAllUsers();
        assertEq(users.length, 1);
        assertEq(users[0], user1);
        assertEq(balances[0], 0.5 ether);
        
        console.log("Basic deposit test passed");
    }

    function testMultipleDeposits() public {
        console.log("=== Testing Multiple Deposits ===");
        
        vm.deal(user1, 1 ether);
        vm.deal(user2, 2 ether);
        vm.deal(user3, 1 ether);
        
        // User1 deposits 1 ETH
        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        
        // User2 deposits 2 ETH (should be first)
        vm.prank(user2);
        bank.deposit{value: 2 ether}();
        
        // User3 deposits 0.5 ETH (should be last)
        vm.prank(user3);
        bank.deposit{value: 0.5 ether}();
        
        (address[] memory users, uint256[] memory balances) = bank.getAllUsers();
        
        assertEq(users.length, 3);
        assertEq(users[0], user2); // 2 ETH
        assertEq(users[1], user1); // 1 ETH
        assertEq(users[2], user3); // 0.5 ETH
        
        assertEq(balances[0], 2 ether);
        assertEq(balances[1], 1 ether);
        assertEq(balances[2], 0.5 ether);
        
        console.log("Multiple deposits test passed");
    }

    function testExistingUserDeposit() public {
        console.log("=== Testing Existing User Deposit ===");
        
        vm.deal(user1, 2 ether);
        vm.deal(user2, 2 ether);
        
        // User1 deposits 1 ETH
        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        
        // User2 deposits 2 ETH
        vm.prank(user2);
        bank.deposit{value: 2 ether}();
        
        // User1 deposits another 1 ETH (total 2 ETH, should move to first position)
        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        
        (address[] memory users, uint256[] memory balances) = bank.getAllUsers();
        
        assertEq(users.length, 2);
        assertEq(users[0], user2); // 2 ETH (deposited first, stays first)
        assertEq(users[1], user1); // 2 ETH (deposited later, same balance)
        
        assertEq(balances[0], 2 ether);
        assertEq(balances[1], 2 ether);
        
        console.log("Existing user deposit test passed");
    }

    function testWithdraw() public {
        console.log("=== Testing Withdraw ===");
        
        vm.deal(user1, 1 ether);
        
        // User1 deposits 1 ETH
        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        
        // User1 withdraws 0.3 ETH
        vm.prank(user1);
        bank.withdraw(0.3 ether);
        
        assertEq(bank._balances(user1), 0.7 ether);
        assertEq(bank.getTotalUsers(), 1);
        
        (address[] memory users, uint256[] memory balances) = bank.getAllUsers();
        assertEq(users.length, 1);
        assertEq(users[0], user1);
        assertEq(balances[0], 0.7 ether);
        
        console.log("Withdraw test passed");
    }

    function testWithdrawAll() public {
        console.log("=== Testing Withdraw All ===");
        
        vm.deal(user1, 1 ether);
        
        // User1 deposits 1 ETH
        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        
        assertEq(bank.getTotalUsers(), 1);
        
        // User1 withdraws all 1 ETH
        vm.prank(user1);
        bank.withdraw(1 ether);
        
        assertEq(bank._balances(user1), 0);
        assertEq(bank.getTotalUsers(), 0);
        
        (address[] memory users, uint256[] memory balances) = bank.getAllUsers();
        assertEq(users.length, 0);
        
        console.log("Withdraw all test passed");
    }

    function testWithdrawRepositioning() public {
        console.log("=== Testing Withdraw Repositioning ===");
        
        vm.deal(user1, 2 ether);
        vm.deal(user2, 1 ether);
        
        // User1 deposits 2 ETH
        vm.prank(user1);
        bank.deposit{value: 2 ether}();
        
        // User2 deposits 1 ETH
        vm.prank(user2);
        bank.deposit{value: 1 ether}();
        
        // User1 withdraws 1 ETH (leaving 1 ETH, same as user2)
        vm.prank(user1);
        bank.withdraw(1 ether);
        
        (address[] memory users, uint256[] memory balances) = bank.getAllUsers();
        
        assertEq(users.length, 2);
        assertEq(balances[0], 1 ether);
        assertEq(balances[1], 1 ether);
        
        console.log("Withdraw repositioning test passed");
    }
}
