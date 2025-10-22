# StackFlow: Automated Profit-Sharing Pool

**Version:** 1.1.0  
**Language:** Clarity (Stacks Blockchain)  
**License:** MIT

## Overview

StackFlow is a decentralized smart contract that enables creators, teams, and DAOs to automatically share incoming STX profits among participants based on predefined share allocations. Perfect for collaborative projects, team treasuries, and decentralized organizations that need transparent, automated fund distribution.

## Features

✨ **Automated Distribution** - Set it and forget it. Profits are distributed automatically based on participant shares.

🔐 **Owner-Controlled** - Only pool owners can initiate distributions, ensuring security and control.

👥 **Flexible Participants** - Support up to 100 participants per pool with custom share allocations.

📊 **Transparent Tracking** - All pool data is immutable and queryable on-chain.

🛡️ **Robust Validation** - Comprehensive error handling and pool state verification.

## How It Works

1. **Create a Pool** - Owner defines participants and their share percentages
2. **Deposit Funds** - Anyone can deposit STX into the pool
3. **Distribute Profits** - Owner triggers distribution to send funds to all participants based on shares
4. **Track History** - All transactions are recorded on-chain

## Quick Start

### Deploy the Contract

```bash
# Using Clarinet
clarinet contract deploy stackflow

# Or deploy to Stacks testnet/mainnet using your preferred tool
