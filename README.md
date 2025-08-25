# BookChain 📚⛓️

A comprehensive decentralized reading platform built on Stacks blockchain that transforms literary engagement through blockchain-based progress tracking, community reviews, and knowledge token rewards.

## 🌟 Overview

BookChain creates a vibrant ecosystem where book lovers can track their reading journey, share insights, and earn rewards for literary participation. Built on the principle that reading should be celebrated, measured, and incentivized, BookChain bridges the gap between traditional reading habits and modern blockchain technology.

## ✨ Key Features

### 📖 Reading Progress Tracking
- **Real-time Progress Monitoring**: Track pages read, time spent, and reading streaks
- **Milestone Rewards**: Earn 25 BKT tokens for every 100 pages read
- **Completion Certificates**: Get 100 BKT tokens for completing books
- **Reading Analytics**: Detailed statistics on your reading habits

### 🏆 Gamified Reading Experience
- **Daily Reading Goals**: Set and track daily page targets
- **Achievement System**: Unlock milestones and earn reputation points
- **Reading Streaks**: Maintain consecutive reading days for bonus rewards
- **Leaderboards**: Compete with other readers in the community

### 💎 Knowledge Token Economy (BKT)
- **Earn While Reading**: Get rewarded for every reading activity
- **Token Rewards**:
  - 100 BKT for completing a book
  - 50 BKT for writing quality reviews
  - 25 BKT for reaching reading milestones
  - 10 BKT for meeting daily reading goals

### 📝 Community Reviews & Ratings
- **Verified Reviews**: Reviews from users who actually read the books
- **Star Ratings**: 1-5 star rating system with weighted averages
- **Helpful Voting**: Community-driven review quality assessment
- **Review Rewards**: Earn tokens for contributing valuable insights

### 📚 Decentralized Book Registry
- **Community-Driven Catalog**: Users can add books to the platform
- **Book Verification**: Quality control through admin verification
- **Rich Metadata**: ISBN, categories, page counts, and more
- **Reading Statistics**: Track popularity and engagement metrics

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet recommended)
- STX tokens for transaction fees
- Access to Stacks blockchain (mainnet or testnet)

### Installation & Deployment

1. **Clone the Repository**
   ```bash
   git clone https://github.com/your-org/bookchain
   cd bookchain
   ```

2. **Install Clarinet (Stacks Development Tool)**
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   cargo install clarinet-cli
   ```

3. **Initialize Project**
   ```bash
   clarinet new bookchain-project
   cd bookchain-project
   ```

4. **Deploy Contract**
   ```bash
   # For testnet deployment
   clarinet console
   
   # Or deploy to mainnet
   clarinet deploy --network mainnet
   ```

## 📋 Contract Functions

### Token Functions
- `get-balance(user)` - Check BKT token balance
- `transfer(amount, sender, recipient, memo)` - Transfer tokens
- `get-total-supply()` - Get total token supply

### Book Management
- `add-book(title, author, isbn, total-pages, category)` - Add new book
- `verify-book(book-id)` - Verify book (admin only)
- `get-book(book-id)` - Get book information

### Reading Progress
- `start-reading(book-id)` - Begin reading a book
- `update-reading-progress(book-id, current-page, time-spent)` - Update progress
- `get-reading-progress(reader, book-id)` - Check reading status

### Reviews & Ratings
- `add-review(book-id, rating, review-text)` - Submit book review
- `get-book-review(review-id)` - Get review details

### User Profile
- `update-username(new-username)` - Set profile username
- `get-user-profile(user)` - Get user statistics

### Daily Goals
- `set-daily-goal(pages-goal)` - Set daily reading target
- `update-daily-progress(pages-read)` - Update daily progress

## 🎯 Usage Examples

### Adding a New Book
```clarity
(contract-call? .bookchain add-book 
  "The Stacks Handbook" 
  "Muneeb Ali" 
  "978-1234567890" 
  u300 
  "Technology")
```

### Starting to Read
```clarity
(contract-call? .bookchain start-reading u1)
```

### Updating Progress
```clarity
(contract-call? .bookchain update-reading-progress u1 u50 u60)
;; Read 50 pages in 60 minutes
```

### Writing a Review
```clarity
(contract-call? .bookchain add-review 
  u1 
  u5 
  "Excellent introduction to blockchain technology!")
```

## 🏗️ Smart Contract Architecture

### Data Structures

- **Books**: Registry of all books with metadata and statistics
- **User Profiles**: Reading statistics, reputation, and achievements
- **Reading Progress**: Real-time tracking of reading sessions
- **Reviews**: Community feedback and ratings
- **Daily Goals**: Personal reading targets and achievements
- **Milestones**: Achievement tracking system

### Token Economics

BookChain uses a deflationary token model with the following characteristics:
- **Maximum Supply**: 1,000,000 BKT tokens
- **Precision**: 6 decimal places
- **Earning Mechanisms**: Reading, reviewing, goal completion
- **Utility**: Governance, premium features, community rewards

## 🛡️ Security Features

- **Access Control**: Owner-only functions for critical operations
- **Input Validation**: Comprehensive parameter checking
- **Duplicate Prevention**: Guards against duplicate reviews and progress
- **Token Safety**: Safe arithmetic operations and supply limits
- **Error Handling**: Detailed error codes and messages

## 🤝 Contributing

We welcome contributions from the community! Here's how you can help:

1. **Report Bugs**: Submit issues with detailed descriptions
2. **Feature Requests**: Propose new functionality
3. **Code Contributions**: Submit pull requests with improvements
4. **Documentation**: Help improve our documentation
5. **Testing**: Help test the platform and report issues

### Development Setup

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📊 Roadmap

### Phase 1: Core Platform ✅
- [x] Smart contract development
- [x] Basic reading tracking
- [x] Token rewards system
- [x] Community reviews

### Phase 2: Enhanced Features 🚧
- [ ] Mobile app development
- [ ] Advanced analytics dashboard
- [ ] Social features and following
- [ ] Book recommendations engine

### Phase 3: Ecosystem Expansion 📋
- [ ] Publisher partnerships
- [ ] NFT book certificates
- [ ] Cross-chain compatibility
- [ ] DAO governance implementation

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋 Support & Community

- **Discord**: [Join our community](https://discord.gg/bookchain)
- **Twitter**: [@BookChainApp](https://twitter.com/BookChainApp)
- **Documentation**: [docs.bookchain.app](https://docs.bookchain.app)
- **Email**: support@bookchain.app

## 🎉 Acknowledgments

- Built on the amazing Stacks blockchain platform
- Inspired by the global reading community
- Special thanks to all beta testers and contributors

---

**Happy Reading! 📚✨**

*BookChain: Where every page turns into value.*
