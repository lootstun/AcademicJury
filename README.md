# AcademicJury

A transparent voting system for research publication and conference presentation selection built on the Stacks blockchain using Clarity smart contracts.

## Description

AcademicJury enables academic institutions to conduct transparent and fair voting processes for selecting research papers for publication or conference presentations. The system manages submissions, jury members, voting processes, and results in a decentralized manner, ensuring transparency and immutability of the review process.

## Features

- **Decentralized Submission Management**: Authors can submit research papers with title and description
- **Jury Member Management**: Contract owner can add/remove qualified jury members with specializations
- **Transparent Voting System**: Jury members vote on submissions with scores (1-10) and comments
- **Automated Score Calculation**: Real-time calculation of average scores and vote counts
- **Status Tracking**: Submissions progress through pending, under review, accepted, or rejected states
- **Access Control**: Role-based permissions for authors, jury members, and contract owner
- **Vote Integrity**: Prevents duplicate voting and ensures only active jury members can vote
- **Voting Control**: Contract owner can open/close voting periods

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Contract Architecture

The smart contract includes the following main components:

#### Data Structures
- **Submissions**: Store paper details, author info, voting statistics, and status
- **Jury Members**: Track active members with specializations and registration dates
- **Votes**: Record individual votes with scores, comments, and timestamps
- **Submission Authors**: Link authors to their submissions

#### Status Types
- `STATUS_PENDING` (0): Initial submission state
- `STATUS_UNDER_REVIEW` (1): Voting in progress
- `STATUS_ACCEPTED` (2): Paper accepted
- `STATUS_REJECTED` (3): Paper rejected

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (for package management)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AcademicJury
```

2. Navigate to the contract directory:
```bash
cd AcademicJury_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### For Contract Owner

#### Add Jury Member
```clarity
(contract-call? .AcademicJury add-jury-member 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 "Computer Science")
```

#### Toggle Voting Status
```clarity
(contract-call? .AcademicJury toggle-voting)
```

#### Finalize Submission
```clarity
(contract-call? .AcademicJury finalize-submission u1 true) ;; Accept submission 1
```

### For Authors

#### Submit Paper
```clarity
(contract-call? .AcademicJury submit-paper "Machine Learning in Healthcare" "This paper explores the application of ML algorithms in medical diagnosis...")
```

### For Jury Members

#### Vote on Submission
```clarity
(contract-call? .AcademicJury vote-on-submission u1 u8 "Well-structured paper with solid methodology. Minor improvements needed in conclusion.")
```

### Query Functions

#### Get Submission Details
```clarity
(contract-call? .AcademicJury get-submission u1)
```

#### Check Jury Member Status
```clarity
(contract-call? .AcademicJury is-jury-member 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Check Voting Status
```clarity
(contract-call? .AcademicJury is-voting-open)
```

## Contract Functions Documentation

### Public Functions

#### `add-jury-member(member: principal, specialization: string-ascii 50)`
- **Description**: Adds a new jury member (owner only)
- **Parameters**:
  - `member`: Principal address of the jury member
  - `specialization`: Academic specialization field
- **Returns**: `(response bool uint)`
- **Errors**: `ERR_UNAUTHORIZED`, `ERR_ALREADY_EXISTS`

#### `remove-jury-member(member: principal)`
- **Description**: Removes a jury member (owner only)
- **Parameters**: `member`: Principal address to remove
- **Returns**: `(response bool uint)`
- **Errors**: `ERR_UNAUTHORIZED`, `ERR_NOT_FOUND`

#### `submit-paper(title: string-ascii 100, description: string-ascii 500)`
- **Description**: Submit a research paper for review
- **Parameters**:
  - `title`: Paper title (max 100 characters)
  - `description`: Paper description (max 500 characters)
- **Returns**: `(response uint uint)` - submission ID
- **Errors**: None (all users can submit)

#### `vote-on-submission(submission-id: uint, score: uint, comments: string-ascii 300)`
- **Description**: Vote on a submission (jury members only)
- **Parameters**:
  - `submission-id`: ID of submission to vote on
  - `score`: Score from 1-10
  - `comments`: Review comments (max 300 characters)
- **Returns**: `(response bool uint)`
- **Errors**: `ERR_UNAUTHORIZED`, `ERR_NOT_FOUND`, `ERR_ALREADY_VOTED`, `ERR_INVALID_SCORE`, `ERR_VOTING_CLOSED`, `ERR_SUBMISSION_NOT_ACTIVE`

#### `finalize-submission(submission-id: uint, accepted: bool)`
- **Description**: Finalize voting result (owner only)
- **Parameters**:
  - `submission-id`: ID of submission to finalize
  - `accepted`: Whether to accept or reject
- **Returns**: `(response bool uint)`
- **Errors**: `ERR_UNAUTHORIZED`, `ERR_NOT_FOUND`, `ERR_INVALID_STATUS`

#### `toggle-voting()`
- **Description**: Open or close voting period (owner only)
- **Returns**: `(response bool uint)` - new voting status
- **Errors**: `ERR_UNAUTHORIZED`

### Read-Only Functions

#### `get-submission(submission-id: uint)`
Returns submission details including title, author, scores, and status.

#### `get-jury-member(member: principal)`
Returns jury member information including specialization and status.

#### `get-vote(submission-id: uint, voter: principal)`
Returns vote details for a specific submission and voter.

#### `get-submission-counter()`
Returns the current submission counter.

#### `is-voting-open()`
Returns whether voting is currently open.

#### `is-jury-member(member: principal)`
Checks if a principal is an active jury member.

#### `has-voted(submission-id: uint, voter: principal)`
Checks if a voter has already voted on a submission.

## Deployment Guide

### Local Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contract contracts/AcademicJury.clar
```

### Testnet Deployment

1. Configure network in `Clarinet.toml`
2. Deploy using Clarinet:
```bash
clarinet publish --testnet
```

### Mainnet Deployment

1. Update configuration for mainnet
2. Deploy with proper security considerations:
```bash
clarinet publish --mainnet
```

## Security Notes

### Access Control
- **Contract Owner**: Can add/remove jury members, finalize submissions, and control voting periods
- **Jury Members**: Can only vote on submissions (once per submission)
- **Authors**: Can submit papers but cannot vote on their own submissions
- **Public**: Can read submission data and voting results

### Security Features
- **Single Vote Enforcement**: Each jury member can vote only once per submission
- **Score Validation**: Votes must be between 1-10
- **Status Checks**: Voting only allowed on pending submissions during open periods
- **Immutable Records**: All votes and submissions are permanently recorded on-chain

### Best Practices
- Regularly review jury member list for active participation
- Set clear voting periods with defined start/end times
- Ensure jury members understand the scoring criteria (1-10 scale)
- Monitor submission quality and implement additional validation if needed

### Known Limitations
- No mechanism to update submission details after creation
- Fixed scoring range (1-10) cannot be customized
- No automatic finalization based on score thresholds
- Limited text length for titles, descriptions, and comments

## Error Codes

- `u100` - `ERR_UNAUTHORIZED`: Caller lacks required permissions
- `u101` - `ERR_NOT_FOUND`: Requested resource does not exist
- `u102` - `ERR_ALREADY_EXISTS`: Resource already exists (e.g., duplicate jury member)
- `u103` - `ERR_INVALID_STATUS`: Invalid submission status for requested operation
- `u104` - `ERR_VOTING_CLOSED`: Voting period is not active
- `u105` - `ERR_ALREADY_VOTED`: Jury member has already voted on this submission
- `u106` - `ERR_INVALID_SCORE`: Score must be between 1-10
- `u107` - `ERR_SUBMISSION_NOT_ACTIVE`: Submission is not in pending status

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run `clarinet check` and `clarinet test`
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions and support, please open an issue in the GitHub repository or contact the development team.