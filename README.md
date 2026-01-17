# NFTBid Contract

Smart contract for NFT bidding and auctions, built with Hardhat.

## Features

- NFT Minting (ERC721)
- Auction functionality (Placeholder - based on folder name)
- Deployment scripts for Amoy and Sepolia networks

## Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Configure environment variables:
   - Copy `.env.example` to `.env`
   - Fill in your `RPC_URL` and `PRIVATE_KEY`

3. Compile contracts:
   ```bash
   npx hardhat compile
   ```

4. Run tests:
   ```bash
   npx hardhat test
   ```

## Deployment

Deploy to a specific network:
```bash
npx hardhat run scripts/deploy.js --network <network-name>
```
Valid network names include `amoy` and `sepolia` (as configured in `hardhat.config.js`).
