// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {PiggyBank} from "../src/PiggyBank.sol";

contract PiggyBankTest is Test {
    PiggyBank public piggyBank;
    address public alice = makeAddr("alice");

    uint256 constant DEPOSIT_AMOUNT = 1 ether;
    uint256 constant LOCK_DURATION = 7 days;

    function setUp() public {
        piggyBank = new PiggyBank();
        vm.deal(alice, 10 ether);
    }

    function test_DepositSuccess() public {
        vm.prank(alice);
        piggyBank.deposit{value: DEPOSIT_AMOUNT}(LOCK_DURATION);

        assertEq(piggyBank.balances(alice), DEPOSIT_AMOUNT);
        assertEq(piggyBank.unlockTime(alice), block.timestamp + LOCK_DURATION);
    }

    function test_RevertWhen_ZeroDeposit() public {
        vm.prank(alice);
        vm.expectRevert(PiggyBank.ZeroDeposit.selector);
        piggyBank.deposit{value: 0}(LOCK_DURATION);
    }

    function test_RevertWhen_InvalidLockDuration() public {
        vm.prank(alice);
        vm.expectRevert(PiggyBank.InvalidLockDuration.selector);
        piggyBank.deposit{value: DEPOSIT_AMOUNT}(0);
    }

    function test_MonotonicLockExtension() public {
        vm.startPrank(alice);
        piggyBank.deposit{value: DEPOSIT_AMOUNT}(7 days);
        uint256 initialUnlock = piggyBank.unlockTime(alice);

        // Deposit lagi dengan durasi lebih pendek -> unlockTime tidak boleh berkurang
        piggyBank.deposit{value: DEPOSIT_AMOUNT}(2 days);
        assertEq(piggyBank.unlockTime(alice), initialUnlock);
        assertEq(piggyBank.balances(alice), 2 ether);

        // Deposit lagi dengan durasi lebih panjang -> unlockTime diperbarui
        piggyBank.deposit{value: DEPOSIT_AMOUNT}(14 days);
        assertEq(piggyBank.unlockTime(alice), block.timestamp + 14 days);
        vm.stopPrank();
    }

    function test_RevertWhen_WithdrawWhileLocked() public {
        vm.prank(alice);
        piggyBank.deposit{value: DEPOSIT_AMOUNT}(LOCK_DURATION);

        uint256 expectedUnlock = block.timestamp + LOCK_DURATION;
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(
                PiggyBank.StillLocked.selector,
                block.timestamp,
                expectedUnlock
            )
        );
        piggyBank.withdraw();
    }

    function test_WithdrawAfterUnlock() public {
        vm.prank(alice);
        piggyBank.deposit{value: DEPOSIT_AMOUNT}(LOCK_DURATION);

        vm.warp(block.timestamp + LOCK_DURATION);

        uint256 balanceBefore = alice.balance;
        vm.prank(alice);
        piggyBank.withdraw();

        assertEq(piggyBank.balances(alice), 0);
        assertEq(piggyBank.unlockTime(alice), 0);
        assertEq(alice.balance, balanceBefore + DEPOSIT_AMOUNT);
    }

    function test_RevertWhen_WithdrawZeroBalance() public {
        vm.prank(alice);
        vm.expectRevert(PiggyBank.ZeroBalance.selector);
        piggyBank.withdraw();
    }

    function testFuzz_DepositAndWithdraw(uint96 amount, uint32 duration) public {
        vm.assume(amount > 0);
        vm.assume(duration > 0);

        vm.deal(alice, amount);
        vm.prank(alice);
        piggyBank.deposit{value: amount}(duration);

        vm.warp(block.timestamp + duration);

        vm.prank(alice);
        piggyBank.withdraw();

        assertEq(alice.balance, amount);
    }
}