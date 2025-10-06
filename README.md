# KipuBank Smart Contract Project
This repository contains the smart contract and deployment files for the **KipuBank** project. It is a non-custodial decentralized banking contract built with **Solidity** and **Hardhat** that allows users to deposit and withdraw ETH based on predefined rules and enforced transaction limits.

The contract has been successfully deployed and verified on the **Sepolia Testnet**.

The project was built using the **Hardhat** development environment, **Solidity 0.8.26**, and deployed to the **Sepolia Testnet**.

---

## 🚀 Deployment Status

| Network | Contract Name | Contract Address | Status |
| :--- | :--- | :--- | :--- |
| **Sepolia** | `KipuBank` | **0xf05E219175EBa175bEdA5cddB90E057a589241C2** | Verified |

**View the Verified Code on SepoliaScan:**
[https://sepolia.etherscan.io/address/0xf05E219175EBa175bEdA5cddB90E057a589241C2#code](https://sepolia.etherscan.io/address/0xf05E219175EBa175bEdA5cddB90E057a589241C2#code)

---

## 📋 Technical Details

### Contract Functions

The KipuBank contract includes the following core functions:

| Function | Visibility | Description |
| :--- | :--- | :--- |
| `deposit()` | `external payable` | Allows users to send ETH to the contract. |
| `withdraw(uint256 _amount)` | `external` | Allows users to withdraw their ETH, subject to transaction limits. |
| `getTotalBalance()` | `public view` | Returns the total ETH balance of the contract. |
| `getBalance(address _user)` | `public view` | Returns the deposit balance for a specific user. |

### Constructor Arguments

The contract was deployed with the following initial parameters (defined in `scripts/deploy.js`):

| Parameter | Value (Wei) | Value (ETH) | Description |
| :--- | :--- | :--- | :--- |
| `_bankCap` | **1000000000000000000** | **1.0 ETH** | The maximum total balance the bank can hold. |
| `_maxWithdrawalPerTx` | **10000000000000000** | **0.01 ETH** | The maximum amount a user can withdraw in a single transaction. |

---

## ⚙️ Development Environment & Execution

This section provides instructions to compile, test, and verify the project.

### Installation

1. Clone the repository:
   ```bash
   git clone [YOUR_REPO_URL]
   cd kipu-bank2

2. Install dependencies:
    npm install

3. Configure the .env file with your ALCHEMY_API_KEY, PRIVATE_KEY, and ETHERSCAN_API_KEY.

Execution Commands

### Execution Commands

| Task | Command | Description |
| :--- | :--- | :--- |
| **Compile** | `npx hardhat compile` | Compiles the Solidity contracts. |
| **Test** | `npx hardhat test` | Runs the Mocha tests defined in the `test/` directory. |
| **Deploy** | `npx hardhat run scripts/deploy.js --network sepolia` | Deploys the KipuBank contract to Sepolia. |
| **Verify** | `npx hardhat verify --network sepolia --contract contracts/KipuBank.sol:KipuBank 0xf05E219175EBa175bEdA5cddB90E057a589241C2 "1000000000000000000" "10000000000000000"` | Verifies the code on SepoliaScan. |