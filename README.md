# 🐷 Piggy Bank (Time-Locked ETH Vault)

![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.20-363636?style=flat-square&logo=solidity)
![Foundry](https://img.shields.io/badge/Built%20with-Foundry-FFDB1C?style=flat-square)
![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

A gas-optimized, non-custodial Ethereum smart contract that enables users to lock ETH for a predetermined duration—acting as an on-chain personal piggy bank with strict time-based withdrawal enforcement.

> Built as part of my daily smart contract engineering series on Instagram ([@cahyorom](https://instagram.com/cahyorom)).

---

## Overview

`PiggyBank` (implemented via `TimeLockVault.sol`) enforces disciplined savings on-chain. Once ETH is deposited alongside a lock duration, funds remain strictly inaccessible until the target Unix timestamp (`block.timestamp`) is reached.

### Key Architectural Highlights

- **Checks-Effects-Interactions (CEI):** State variables (`balances` and `unlockTime`) are zeroed out prior to external ETH calls to prevent reentrancy vulnerabilities.
- **Custom Errors:** Replaces expensive revert strings (`require(..., "string")`) with gas-efficient custom errors (`StillLocked`, `ZeroDeposit`, `ZeroBalance`, `InvalidLockDuration`, `TransferFailed`).
- **Monotonic Lock Extension:** Topping up an active deposit only updates the unlock timestamp if the new schedule exceeds the existing lock deadline, preventing accidental lock resets.
- **Indexed Event Logs:** Emits `Deposited` and `Withdrawn` events with indexed user addresses for clean off-chain indexing.

---

## Project Structure

```text
piggy-bank/
├── src/
│   └── PiggyBank.sol       # Core time-locked vault implementation
├── test/
│   └── PiggyBank.t.sol     # Unit & fuzz tests using Foundry cheatcodes
├── script/
│   └── PiggyBank.s.sol            # Deployment script
├── foundry.toml                # Foundry configuration
└── README.md
```

---

## Getting Started

### Prerequisites

Ensure you have [Foundry](https://book.getfoundry.sh/getting-started/installation) installed on your machine:

```bash
curl -L [https://foundry.paradigm.xyz](https://foundry.paradigm.xyz) | bash
foundryup
```

### Installation & Build

Clone the repository and compile the contracts:

```bash
git clone [https://github.com/cahyoromadhon/piggy-bank.git](https://github.com/cahyoromadhon/piggy-bank.git)
cd piggy-bank
forge build
```

---

## Testing

Run the full test suite, including time-manipulation tests (`vm.warp`) and fuzzing:

```bash
forge test -vvv
```

To inspect gas consumption per function call:

```bash
forge test --gas-report
```

---

## Contract Interface

### Write Functions

| Function | Parameters | Description |
| :--- | :--- | :--- |
| `deposit` | `uint256 lockDurationInSeconds` | Locks sent `msg.value` (ETH) for the specified duration in seconds. |
| `withdraw` | *None* | Transfers the caller's entire ETH balance once `block.timestamp >= unlockTime`. |

### Read Functions

| Function | Parameters | Returns | Description |
| :--- | :--- | :--- | :--- |
| `balances` | `address user` | `uint256` | Returns the total locked ETH balance (in wei) for a given address. |
| `unlockTime` | `address user` | `uint256` | Returns the Unix timestamp when the user's funds become withdrawable. |

---

## Security Considerations

- **Irreversible Locks:** There is no administrative backdoor or emergency override. Funds locked with an excessively long duration cannot be recovered early.
- **ETH Only:** This contract natively supports ETH via `msg.value`. ERC-20 tokens sent directly to the contract address are not tracked.

---

## Author

**Cahyo Romadhon**  
- GitHub: [@cahyoromadhon](https://github.com/cahyoromadhon)  
- Portfolio: [cahyorom.site](https://cahyorom.site)  
- Instagram: [@cahyorom](https://instagram.com/cahyorom)

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.