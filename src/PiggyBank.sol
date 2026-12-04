// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PiggyBank {
    error ZeroDeposit();
    error ZeroBalance();
    error InvalidLockDuration();
    error StillLocked(uint256 currentTimeStamp, uint256 unlockTimeStamp);
    error TransferFailed();

    event Deposit(address indexed user, uint256 amount, uint256 unlockTimeStamp);
    event Withdraw(address indexed user, uint256 amount);

    mapping(address => uint256) public balances;
    mapping(address => uint256) public unlockTime;

    function deposit(uint256 lockDurationInSeconds) external payable {
        if (msg.value == 0) revert ZeroDeposit();
        if (lockDurationInSeconds == 0) revert InvalidLockDuration();

        uint256 newUnlockTime = block.timestamp + lockDurationInSeconds;

        if (newUnlockTime > unlockTime[msg.sender]) {
            unlockTime[msg.sender] = newUnlockTime;
        }

        balances[msg.sender] += msg.value;

        emit Deposit(msg.sender, msg.value, unlockTime[msg.sender]);
    }

    function withdraw() external {

        uint256 userUnlockTime = unlockTime[msg.sender];

        if (block.timestamp < userUnlockTime) {
            revert StillLocked(block.timestamp, userUnlockTime);
        }

        uint256 amount = balances[msg.sender];
        if (amount == 0) revert ZeroBalance();

        balances[msg.sender] = 0;
        unlockTime[msg.sender] = 0;

        emit Withdraw(msg.sender, amount);

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        if (!success) revert TransferFailed();
    }
}