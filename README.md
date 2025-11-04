# 🏥 Medical Equipment Donation Tracker

A decentralized solution for tracking medical equipment donations to rural clinics using Stacks blockchain.

## 🎯 Purpose

This smart contract ensures transparency and accountability in the medical equipment donation supply chain by tracking equipment from donor to recipient using blockchain technology.

## ✨ Features

- 📦 Tokenized equipment records
- 🔄 Milestone tracking (donation → transit → receipt)
- 🔍 QR code verification system
- 📊 Public tracking dashboard
- ✅ Verifier authorization system

## 🚀 Getting Started

### Prerequisites

- Clarinet
- Stacks wallet

### Contract Functions

1. `initialize-contract`: Set up initial verifier
2. `add-verifier`: Add authorized verifiers
3. `create-donation`: Register new equipment donation
4. `update-status`: Update donation status and location
5. `get-donation-details`: View donation information
6. `get-donation-milestones`: Track donation progress
7. `verify-qr-code`: Verify equipment authenticity

## 📝 Usage Example

```clarity
;; Create a new donation
(contract-call? .medical-equipment-donation-tracker create-donation "Ventilator" "SN123456" 'STNHKEPYEPJ8ET55ZZ0M5A34J0R3N5FM2CMMMAZ6)

;; Update donation status
(contract-call? .medical-equipment-donation-tracker update-status u1 "in-transit" "Transport Hub A")
```

## 🔐 Security

- Admin-only functions for verifier management
- Authorized verifier checks for status updates
- Unique QR codes for each donation
```

Git commit message:
```
feat: Implement Medical Equipment Donation Tracker smart contract MVP
```

PR Title:
```
✨ Add Medical Equipment Donation Tracker Smart Contract
```

PR Description:
```
This PR implements the core Medical Equipment Donation Tracker smart contract with the following features:

- Donation registration system
- Status tracking with milestones
- QR code verification
- Authorized verifier management
- Donation details lookup

The implementation focuses on essential features for tracking medical equipment donations from donor to recipient, ensuring transparency and accountability throughout the process.

Testing completed:
- Contract deployment
- Basic function execution
- Authorization checks

## 🔄 New Feature: Donation Recall

Empowers donors with the ability to withdraw their equipment donations prior to final receipt by the clinic. This feature introduces a `recall-donation` function that enables flexible donation management, allowing donors to adapt to changing circumstances while maintaining system integrity.

## 🔄 New Feature: Donation Transfer

Introduces a `transfer-donation` function that allows recipients to seamlessly redistribute received equipment to alternative clinics or recipients. This mechanism enhances resource allocation flexibility, enabling dynamic redistribution of medical equipment based on evolving healthcare needs and priorities.

### Updated Features

- 📦 Tokenized equipment records
- 🔄 Milestone tracking (donation → transit → receipt)
- 🔍 QR code verification system
- 📊 Public tracking dashboard
- ✅ Verifier authorization system
- 🔄 Donation recall system for donors
- 🔄 Donation transfer mechanism for recipients

### Updated Contract Functions

1. `initialize-contract`: Set up initial verifier
2. `add-verifier`: Add authorized verifiers
3. `create-donation`: Register new equipment donation
4. `update-status`: Update donation status and location
5. `get-donation-details`: View donation information
6. `get-donation-milestones`: Track donation progress
7. `verify-qr-code`: Verify equipment authenticity
8. `record-condition-assessment`: Record equipment condition
9. `recall-donation`: Allow donors to recall donations before receipt
10. `transfer-donation`: Enable recipients to transfer received donations to new recipients

### Updated Usage Example

```clarity
;; Create a new donation
(contract-call? .medical-equipment-donation-tracker create-donation "Ventilator" "SN123456" 'STNHKEPYEPJ8ET55ZZ0M5A34J0R3N5FM2CMMMAZ6)

;; Update donation status
(contract-call? .medical-equipment-donation-tracker update-status u1 "in-transit" "Transport Hub A")

;; Recall a donation (if not yet received)
(contract-call? .medical-equipment-donation-tracker recall-donation u1)

;; Transfer donation to another recipient (after receipt)
(contract-call? .medical-equipment-donation-tracker transfer-donation u1 'STNHKEPYEPJ8ET55ZZ0M5A34J0R3N5FM2CMMMAZ6)
```

