# Decentralized Marketplace with Business Intelligence

A comprehensive e-commerce smart contract built on the Stacks blockchain that provides a complete marketplace ecosystem with integrated analytics and business intelligence capabilities.

## Overview

This smart contract implements a decentralized marketplace platform featuring product catalog management, secure transaction processing, customer behavior analytics, merchant performance tracking, and comprehensive business intelligence reporting. All commercial activities are transparent and immutably recorded on the blockchain.

## Core Features

### Product Management
- Register new product listings with name, price, inventory, and category
- Update product pricing and inventory levels
- Deactivate product listings
- Track total units sold and sales revenue per product
- Category-based product organization

### Transaction Processing
- Secure purchase execution with inventory validation
- Automatic commission calculation and revenue tracking
- Complete transaction history with timestamps
- STX-based payment processing

### Customer Analytics
- Lifetime purchase count and spending totals
- First and most recent purchase tracking
- Preferred category identification
- Loyalty points accumulation system
- Average transaction value calculations

### Merchant Performance
- Active listing count tracking
- Completed sales count and cumulative revenue
- Reputation rating system
- Registration block tracking
- Account status management

### Category Intelligence
- Product count per category
- Total sales and revenue by category
- Average price calculations per category
- Category performance trends

### Business Intelligence
- Platform-wide statistics and revenue tracking
- Sales analytics report generation
- Customer intelligence reports
- Performance evaluation metrics
- Analytics access control system

## Contract Constants

### Error Codes
- `ERR-ADMINISTRATOR-ONLY (u100)`: Unauthorized admin action
- `ERR-LISTING-NOT-FOUND (u101)`: Product listing does not exist
- `ERR-RECORD-ALREADY-EXISTS (u102)`: Duplicate record error
- `ERR-INVALID-QUANTITY-VALUE (u103)`: Invalid quantity specified
- `ERR-INVALID-PRICE-VALUE (u104)`: Invalid price value
- `ERR-INVENTORY-INSUFFICIENT (u105)`: Not enough inventory available
- `ERR-UNAUTHORIZED-ACCESS (u106)`: Access denied
- `ERR-MARKETPLACE-SUSPENDED (u107)`: Marketplace is not operational
- `ERR-INVALID-NAME-LENGTH (u108)`: Product name length invalid
- `ERR-LISTING-INACTIVE (u109)`: Product listing is disabled
- `ERR-INVALID-COMMISSION-RATE (u110)`: Commission rate out of range
- `ERR-INVALID-BLOCK-RANGE (u111)`: Invalid block height range
- `ERR-INVALID-INVENTORY-AMOUNT (u112)`: Inventory amount out of bounds
- `ERR-INVALID-CATEGORY-NAME (u113)`: Category name invalid

## Public Functions

### Marketplace Operations

#### register-product-listing
Registers a new product in the marketplace catalog.

**Parameters:**
- `product-name`: String (max 50 characters) - Display name of the product
- `price-per-unit`: Uint - Price per unit in STX
- `initial-inventory`: Uint - Starting inventory quantity (0-1,000,000)
- `category-identifier`: String (max 30 characters) - Product category

**Returns:** Uint - New listing ID

#### execute-product-purchase
Processes a customer purchase transaction.

**Parameters:**
- `listing-identifier`: Uint - ID of the product listing
- `purchase-quantity`: Uint - Number of units to purchase

**Returns:** Uint - Transaction ID

#### modify-listing-details
Updates product price and adds inventory.

**Parameters:**
- `listing-identifier`: Uint - ID of the product listing
- `updated-price`: Uint - New price per unit
- `inventory-addition`: Uint - Quantity to add to inventory

**Returns:** Bool - Success status

#### disable-product-listing
Deactivates a product listing from the marketplace.

**Parameters:**
- `listing-identifier`: Uint - ID of the product listing

**Returns:** Bool - Success status

### Administrative Functions

#### adjust-commission-rate
Modifies the platform-wide commission rate.

**Parameters:**
- `new-rate-value`: Uint - New commission rate (0-1000, representing 0-10%)

**Returns:** Bool - Success status

**Authorization:** Administrator only

#### toggle-marketplace-status
Enables or disables marketplace operations.

**Returns:** Bool - New operational status

**Authorization:** Administrator only

#### grant-analyst-access
Grants analytics dashboard access to a specified address.

**Parameters:**
- `analyst-wallet`: Principal - Address to grant access

**Returns:** Bool - Success status

**Authorization:** Administrator only

#### revoke-analyst-access
Removes analytics dashboard access from a specified address.

**Parameters:**
- `analyst-wallet`: Principal - Address to revoke access

**Returns:** Bool - Success status

**Authorization:** Administrator only

### Reporting Functions

#### generate-sales-analytics-report
Generates comprehensive sales analytics for a specified block range.

**Parameters:**
- `start-block-height`: Uint - Starting block height
- `end-block-height`: Uint - Ending block height

**Returns:** Object - Marketplace statistics

**Authorization:** Administrator or authorized analyst

#### generate-customer-intelligence-report
Generates detailed customer behavior and analytics report.

**Parameters:**
- `customer-wallet`: Principal - Customer address

**Returns:** Object - Customer profile and analytics

**Authorization:** Administrator or authorized analyst

## Read-Only Functions

### get-marketplace-statistics
Returns platform-wide operational statistics including total revenue, transaction count, commission rate, and operational status.

### get-listing-details
Retrieves complete product listing information by listing ID.

**Parameters:**
- `listing-identifier`: Uint

### get-transaction-details
Fetches transaction record by transaction ID.

**Parameters:**
- `transaction-identifier`: Uint

### get-customer-analytics-profile
Retrieves customer behavioral profile and purchase history.

**Parameters:**
- `customer-wallet`: Principal

### get-merchant-performance-metrics
Fetches merchant performance metrics and statistics.

**Parameters:**
- `merchant-wallet`: Principal

### get-category-performance-data
Returns category performance data and trends.

**Parameters:**
- `category-identifier`: String (max 30 characters)

### calculate-customer-average-transaction
Computes average transaction value for a specific customer.

**Parameters:**
- `customer-wallet`: Principal

**Returns:** Uint - Average transaction value

### evaluate-product-performance
Evaluates if a product qualifies as high-volume performer.

**Parameters:**
- `listing-identifier`: Uint
- `performance-threshold`: Uint

**Returns:** Bool - Performance status

### verify-analyst-authorization
Checks if an address has analytics dashboard access.

**Parameters:**
- `wallet-address`: Principal

**Returns:** Bool - Authorization status

## Data Structures

### Product Listing
- Display name, unit price, available inventory
- Product category and merchant address
- Total units sold and sales revenue
- Creation timestamp and active status

### Purchase Transaction
- Product ID, customer and merchant addresses
- Purchased quantity and transaction total
- Timestamp and payment type

### Customer Analytics
- Lifetime purchase count and spending total
- Initial and most recent purchase blocks
- Preferred category and loyalty points

### Merchant Performance
- Active listing count and completed sales
- Cumulative revenue and reputation rating
- Registration block and account status

### Category Analytics
- Total products and sales in category
- Category revenue and average price

## Commission Structure

The platform operates on a commission-based revenue model. The default commission rate is 0.25% (25 basis points), configurable by the administrator up to a maximum of 10%.

Commission calculation: `(transaction-total * commission-rate) / 10000`

## Access Control

- **Administrator**: Full control over platform settings, analytics access, and marketplace status
- **Merchants**: Can create and manage their own product listings
- **Customers**: Can purchase products and view their own analytics
- **Analysts**: Can generate reports and access business intelligence data (with granted permission)

## Operational Limits

- Product name: 1-50 characters
- Category name: 1-30 characters
- Inventory range: 0-1,000,000 units
- Commission rate: 0-1000 (0-10%)
- Price: Must be greater than 0

## Usage Examples

### Register a Product
```clarity
(register-product-listing "Laptop Computer" u50000 u100 "Electronics")
```

### Purchase a Product
```clarity
(execute-product-purchase u1 u2)
```

### Update Product Details
```clarity
(modify-listing-details u1 u45000 u50)
```

### Generate Customer Report
```clarity
(generate-customer-intelligence-report 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```