# Bank Mapping List

A decentralized application (dApp) that allows users to deposit ETH and compete for the top 10 leaderboard positions. Built with Solidity smart contracts and a Next.js frontend.

## Features

- **Wallet Connection**: Connect with MetaMask or other injected wallets
- **ETH Deposits**: Deposit ETH into the smart contract
- **Leaderboard**: View the top 10 depositors ranked by balance
- **Real-time Updates**: Automatic UI updates after transactions
- **Responsive Design**: Clean, modern interface that works on all devices

## Tech Stack

### Smart Contract
- **Solidity**: Smart contract development
- **Foundry**: Testing and deployment framework
- **Anvil**: Local blockchain for development

### Frontend
- **Next.js**: React framework with SSR support
- **Wagmi**: React hooks for Ethereum
- **Viem**: TypeScript interface for Ethereum
- **Tailwind CSS**: Utility-first CSS framework

## Project Structure

```
bank-mappinglist/
├── src/
│   └── Bank.sol              # Main smart contract
├── test/
│   └── NewBankLogic.t.sol    # Comprehensive test suite
├── script/
│   └── DeployBank.s.sol      # Deployment script
├── frontend/
│   ├── src/
│   │   ├── app/              # Next.js app directory
│   │   ├── components/       # React components
│   │   ├── hooks/            # Custom React hooks
│   │   └── lib/              # Utilities and configuration
│   └── package.json
├── foundry.toml              # Foundry configuration
└── README.md
```

## Smart Contract Features

### Core Functions
- `deposit()`: Deposit ETH and automatically sort in leaderboard
- `withdraw(uint256 amount)`: Withdraw specified amount of ETH
- `getTop10()`: Get top 10 users with their balances
- `getAllUsers()`: Get all users and their balances
- `getTotalUsers()`: Get total number of users

### Linked List Implementation
The contract uses a sorted linked list to maintain the leaderboard:
- Users are automatically sorted by balance (highest first)
- FIFO (First In, First Out) for users with equal balances
- Efficient insertion and removal operations

## Getting Started

### Prerequisites
- Node.js (v18 or higher)
- Foundry
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd bank-mappinglist
   ```

2. **Install Foundry dependencies**
   ```bash
   forge install
   ```

3. **Install frontend dependencies**
   ```bash
   cd frontend
   npm install
   cd ..
   ```

### Development

1. **Start local blockchain (Anvil)**
   ```bash
   anvil
   ```

2. **Deploy smart contract**
   ```bash
   forge script script/DeployBank.s.sol --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
   ```

3. **Update contract address in frontend**
   ```bash
   # Copy the deployed contract address to frontend/.env.local
   echo "NEXT_PUBLIC_BANK_CONTRACT_ADDRESS=0x..." > frontend/.env.local
   ```

4. **Start frontend development server**
   ```bash
   cd frontend
   npm run dev
   ```

5. **Open in browser**
   Navigate to `http://localhost:3000`

### Testing

Run the comprehensive test suite:
```bash
forge test --match-contract NewBankLogic -vv
```

## Usage

1. **Connect Wallet**: Click "Connect Injected" to connect your MetaMask or other wallet
2. **View Account**: See your wallet address, chain ID, and current bank balance
3. **Deposit ETH**: Enter an amount and click "Deposit" to add ETH to the leaderboard
4. **View Leaderboard**: See the top 10 depositors ranked by balance
5. **Disconnect**: Click "Disconnect" to disconnect your wallet

## Contract Address

The contract is deployed on Anvil local network (Chain ID: 31337):
- **Address**: `0x5FbDB2315678afecb367f032d93F642f64180aa3`
- **Network**: Localhost (http://127.0.0.1:8545)

## Testing Results

All tests pass successfully:
- ✅ Basic deposit functionality
- ✅ Existing user deposit (FIFO for equal balances)
- ✅ Multiple deposits and sorting
- ✅ Withdraw functionality
- ✅ Withdraw all funds
- ✅ Repositioning after withdraw

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request

## License

This project is licensed under the MIT License.

## Acknowledgments

- Built with [Foundry](https://book.getfoundry.sh/)
- Frontend powered by [Next.js](https://nextjs.org/)
- Ethereum integration via [Wagmi](https://wagmi.sh/) and [Viem](https://viem.sh/)
