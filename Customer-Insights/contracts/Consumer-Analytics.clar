;; Decentralized Marketplace with Integrated Business Intelligence Contract
;; This smart contract implements a complete e-commerce ecosystem on the Stacks blockchain,
;; featuring product catalog management, secure transaction processing, customer behavior analytics,
;; merchant performance tracking, and comprehensive business intelligence reporting capabilities.
;; The contract enables decentralized retail operations with built-in analytics for data-driven
;; decision making while maintaining transparency and immutability of all commercial activities.

;; Primary contract administrator address
(define-constant contract-administrator tx-sender)

;; Authorization and validation error codes
(define-constant ERR-ADMINISTRATOR-ONLY (err u100))
(define-constant ERR-LISTING-NOT-FOUND (err u101))
(define-constant ERR-RECORD-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-QUANTITY-VALUE (err u103))
(define-constant ERR-INVALID-PRICE-VALUE (err u104))
(define-constant ERR-INVENTORY-INSUFFICIENT (err u105))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u106))
(define-constant ERR-MARKETPLACE-SUSPENDED (err u107))
(define-constant ERR-INVALID-NAME-LENGTH (err u108))
(define-constant ERR-LISTING-INACTIVE (err u109))
(define-constant ERR-INVALID-COMMISSION-RATE (err u110))
(define-constant ERR-INVALID-BLOCK-RANGE (err u111))
(define-constant ERR-INVALID-INVENTORY-AMOUNT (err u112))
(define-constant ERR-INVALID-CATEGORY-NAME (err u113))

;; Global marketplace configuration settings
(define-data-var platform-commission-rate uint u25)
(define-data-var cumulative-platform-revenue uint u0)
(define-data-var total-transaction-count uint u0)
(define-data-var marketplace-operational-status bool true)

;; Sequential identifier generators for unique records
(define-data-var next-listing-identifier uint u1)
(define-data-var next-transaction-identifier uint u1)

;; Product listing catalog with comprehensive tracking metrics
(define-map product-listings
    { listing-id: uint }
    {
        display-name: (string-ascii 50),
        unit-price: uint,
        available-inventory: uint,
        product-category: (string-ascii 30),
        merchant-address: principal,
        total-units-sold: uint,
        total-sales-revenue: uint,
        listing-created-at: uint,
        listing-status-active: bool
    }
)

;; Complete transaction history for purchase auditing
(define-map purchase-transactions
    { transaction-id: uint }
    {
        purchased-product-id: uint,
        customer-address: principal,
        merchant-address: principal,
        purchased-quantity: uint,
        transaction-total: uint,
        transaction-timestamp: uint,
        payment-type: (string-ascii 20)
    }
)

;; Customer behavioral analytics and engagement tracking
(define-map customer-analytics
    { customer-address: principal }
    {
        lifetime-purchase-count: uint,
        lifetime-spending-total: uint,
        initial-purchase-block: uint,
        most-recent-purchase-block: uint,
        preferred-category: (string-ascii 30),
        accumulated-loyalty-points: uint
    }
)

;; Merchant performance dashboard and reputation system
(define-map merchant-performance
    { merchant-address: principal }
    {
        active-listing-count: uint,
        completed-sales-count: uint,
        cumulative-sales-revenue: uint,
        merchant-reputation-rating: uint,
        merchant-registration-block: uint,
        merchant-account-active: bool
    }
)

;; Category-level business intelligence aggregations
(define-map category-analytics
    { category-name: (string-ascii 30) }
    {
        total-products-in-category: uint,
        total-category-sales: uint,
        total-category-revenue: uint,
        category-average-price: uint
    }
)

;; Authorized analytics personnel access control
(define-map analytics-access-list
    { analyst-address: principal }
    { has-access-permission: bool }
)

;; Validates inventory quantity within operational limits
(define-private (validate-inventory-amount (quantity-value uint))
    (and (>= quantity-value u0) (<= quantity-value u1000000))
)

;; Validates category identifier meets naming requirements
(define-private (validate-category-identifier (category-identifier (string-ascii 30)))
    (and (> (len category-identifier) u0) (<= (len category-identifier) u30))
)

;; Verifies product listing exists in marketplace catalog
(define-private (verify-listing-exists (listing-identifier uint))
    (and (> listing-identifier u0) (< listing-identifier (var-get next-listing-identifier)))
)

;; Retrieves comprehensive platform operational statistics
(define-read-only (get-marketplace-statistics)
    {
        total-revenue: (var-get cumulative-platform-revenue),
        total-transactions: (var-get total-transaction-count),
        commission-rate: (var-get platform-commission-rate),
        is-operational: (var-get marketplace-operational-status)
    }
)

;; Fetches complete product listing information by identifier
(define-read-only (get-listing-details (listing-identifier uint))
    (map-get? product-listings { listing-id: listing-identifier })
)

;; Retrieves transaction record by transaction identifier
(define-read-only (get-transaction-details (transaction-identifier uint))
    (map-get? purchase-transactions { transaction-id: transaction-identifier })
)

;; Fetches customer behavioral profile and purchase history
(define-read-only (get-customer-analytics-profile (customer-wallet principal))
    (map-get? customer-analytics { customer-address: customer-wallet })
)

;; Retrieves merchant performance metrics and statistics
(define-read-only (get-merchant-performance-metrics (merchant-wallet principal))
    (map-get? merchant-performance { merchant-address: merchant-wallet })
)

;; Fetches category performance data and trends
(define-read-only (get-category-performance-data (category-identifier (string-ascii 30)))
    (map-get? category-analytics { category-name: category-identifier })
)

;; Computes average transaction value for specific customer
(define-read-only (calculate-customer-average-transaction (customer-wallet principal))
    (match (map-get? customer-analytics { customer-address: customer-wallet })
        customer-profile
        (let ((total-spent (get lifetime-spending-total customer-profile))
              (total-orders (get lifetime-purchase-count customer-profile)))
            (if (> total-orders u0)
                (/ total-spent total-orders)
                u0))
        u0)
)

;; Evaluates if product qualifies as high-volume performer
(define-read-only (evaluate-product-performance (listing-identifier uint) (performance-threshold uint))
    (match (map-get? product-listings { listing-id: listing-identifier })
        listing-data
        (>= (get total-units-sold listing-data) performance-threshold)
        false)
)

;; Verifies if address has analytics dashboard access
(define-read-only (verify-analyst-authorization (wallet-address principal))
    (default-to false (get has-access-permission (map-get? analytics-access-list { analyst-address: wallet-address })))
)

;; Registers new product listing in marketplace catalog
(define-public (register-product-listing (product-name (string-ascii 50)) (price-per-unit uint) (initial-inventory uint) (category-identifier (string-ascii 30)))
    (let ((new-listing-id (var-get next-listing-identifier))
          (merchant-wallet tx-sender))
        (asserts! (var-get marketplace-operational-status) ERR-MARKETPLACE-SUSPENDED)
        (asserts! (> price-per-unit u0) ERR-INVALID-PRICE-VALUE)
        (asserts! (> (len product-name) u0) ERR-INVALID-NAME-LENGTH)
        (asserts! (validate-inventory-amount initial-inventory) ERR-INVALID-INVENTORY-AMOUNT)
        (asserts! (validate-category-identifier category-identifier) ERR-INVALID-CATEGORY-NAME)
        
        (map-set product-listings
            { listing-id: new-listing-id }
            {
                display-name: product-name,
                unit-price: price-per-unit,
                available-inventory: initial-inventory,
                product-category: category-identifier,
                merchant-address: merchant-wallet,
                total-units-sold: u0,
                total-sales-revenue: u0,
                listing-created-at: block-height,
                listing-status-active: true
            }
        )
        
        (update-merchant-tracking merchant-wallet u1 u0 u0)
        (update-category-aggregates category-identifier u1 u0 u0 price-per-unit)
        (var-set next-listing-identifier (+ new-listing-id u1))
        
        (ok new-listing-id))
)

;; Processes customer purchase and updates all analytics
(define-public (execute-product-purchase (listing-identifier uint) (purchase-quantity uint))
    (let ((customer-wallet tx-sender)
          (new-transaction-id (var-get next-transaction-identifier)))
        (asserts! (var-get marketplace-operational-status) ERR-MARKETPLACE-SUSPENDED)
        (asserts! (> purchase-quantity u0) ERR-INVALID-QUANTITY-VALUE)
        (asserts! (verify-listing-exists listing-identifier) ERR-LISTING-NOT-FOUND)
        
        (match (map-get? product-listings { listing-id: listing-identifier })
            listing-data
            (let ((merchant-wallet (get merchant-address listing-data))
                  (price-per-unit (get unit-price listing-data))
                  (current-inventory (get available-inventory listing-data))
                  (transaction-total (+ price-per-unit purchase-quantity))
                  (platform-fee (/ (* transaction-total (var-get platform-commission-rate)) u10000)))
                
                (asserts! (get listing-status-active listing-data) ERR-LISTING-INACTIVE)
                (asserts! (>= current-inventory purchase-quantity) ERR-INVENTORY-INSUFFICIENT)
                
                (map-set product-listings
                    { listing-id: listing-identifier }
                    (merge listing-data {
                        available-inventory: (- current-inventory purchase-quantity),
                        total-units-sold: (+ (get total-units-sold listing-data) purchase-quantity),
                        total-sales-revenue: (+ (get total-sales-revenue listing-data) transaction-total)
                    })
                )
                
                (map-set purchase-transactions
                    { transaction-id: new-transaction-id }
                    {
                        purchased-product-id: listing-identifier,
                        customer-address: customer-wallet,
                        merchant-address: merchant-wallet,
                        purchased-quantity: purchase-quantity,
                        transaction-total: transaction-total,
                        transaction-timestamp: block-height,
                        payment-type: "STX"
                    }
                )
                
                (update-customer-tracking customer-wallet transaction-total (get product-category listing-data))
                (update-merchant-tracking merchant-wallet u0 purchase-quantity transaction-total)
                (update-category-aggregates (get product-category listing-data) u0 purchase-quantity transaction-total price-per-unit)
                
                (var-set cumulative-platform-revenue (+ (var-get cumulative-platform-revenue) transaction-total))
                (var-set total-transaction-count (+ (var-get total-transaction-count) u1))
                (var-set next-transaction-identifier (+ new-transaction-id u1))
                
                (ok new-transaction-id))
            ERR-LISTING-NOT-FOUND))
)

;; Modifies product pricing and replenishes inventory
(define-public (modify-listing-details (listing-identifier uint) (updated-price uint) (inventory-addition uint))
    (begin
        (asserts! (verify-listing-exists listing-identifier) ERR-LISTING-NOT-FOUND)
        (asserts! (> updated-price u0) ERR-INVALID-PRICE-VALUE)
        (asserts! (validate-inventory-amount inventory-addition) ERR-INVALID-INVENTORY-AMOUNT)
        
        (match (map-get? product-listings { listing-id: listing-identifier })
            listing-data
            (begin
                (asserts! (is-eq tx-sender (get merchant-address listing-data)) ERR-UNAUTHORIZED-ACCESS)
                
                (map-set product-listings
                    { listing-id: listing-identifier }
                    (merge listing-data {
                        unit-price: updated-price,
                        available-inventory: (+ (get available-inventory listing-data) inventory-addition)
                    })
                )
                (ok true))
            ERR-LISTING-NOT-FOUND))
)

;; Disables product listing from active marketplace
(define-public (disable-product-listing (listing-identifier uint))
    (begin
        (asserts! (verify-listing-exists listing-identifier) ERR-LISTING-NOT-FOUND)
        
        (match (map-get? product-listings { listing-id: listing-identifier })
            listing-data
            (begin
                (asserts! (is-eq tx-sender (get merchant-address listing-data)) ERR-UNAUTHORIZED-ACCESS)
                
                (map-set product-listings
                    { listing-id: listing-identifier }
                    (merge listing-data { listing-status-active: false })
                )
                (ok true))
            ERR-LISTING-NOT-FOUND))
)

;; Adjusts platform-wide commission percentage
(define-public (adjust-commission-rate (new-rate-value uint))
    (begin
        (asserts! (is-eq tx-sender contract-administrator) ERR-ADMINISTRATOR-ONLY)
        (asserts! (<= new-rate-value u1000) ERR-INVALID-COMMISSION-RATE)
        (var-set platform-commission-rate new-rate-value)
        (ok true))
)

;; Switches marketplace operational status on or off
(define-public (toggle-marketplace-status)
    (begin
        (asserts! (is-eq tx-sender contract-administrator) ERR-ADMINISTRATOR-ONLY)
        (var-set marketplace-operational-status (not (var-get marketplace-operational-status)))
        (ok (var-get marketplace-operational-status)))
)

;; Grants analytics dashboard access to specified address
(define-public (grant-analyst-access (analyst-wallet principal))
    (begin
        (asserts! (is-eq tx-sender contract-administrator) ERR-ADMINISTRATOR-ONLY)
        (asserts! (not (is-eq analyst-wallet contract-administrator)) ERR-UNAUTHORIZED-ACCESS)
        (map-set analytics-access-list { analyst-address: analyst-wallet } { has-access-permission: true })
        (ok true))
)

;; Removes analytics dashboard access from specified address
(define-public (revoke-analyst-access (analyst-wallet principal))
    (begin
        (asserts! (is-eq tx-sender contract-administrator) ERR-ADMINISTRATOR-ONLY)
        (asserts! (not (is-eq analyst-wallet contract-administrator)) ERR-UNAUTHORIZED-ACCESS)
        (map-set analytics-access-list { analyst-address: analyst-wallet } { has-access-permission: false })
        (ok true))
)

;; Updates customer purchase behavior and loyalty metrics
(define-private (update-customer-tracking (customer-wallet principal) (purchase-amount uint) (purchased-category (string-ascii 30)))
    (let ((existing-profile (default-to
            {
                lifetime-purchase-count: u0,
                lifetime-spending-total: u0,
                initial-purchase-block: block-height,
                most-recent-purchase-block: u0,
                preferred-category: purchased-category,
                accumulated-loyalty-points: u0
            }
            (map-get? customer-analytics { customer-address: customer-wallet }))))
        
        (map-set customer-analytics
            { customer-address: customer-wallet }
            {
                lifetime-purchase-count: (+ (get lifetime-purchase-count existing-profile) u1),
                lifetime-spending-total: (+ (get lifetime-spending-total existing-profile) purchase-amount),
                initial-purchase-block: (if (is-eq (get lifetime-purchase-count existing-profile) u0) 
                                   block-height 
                                   (get initial-purchase-block existing-profile)),
                most-recent-purchase-block: block-height,
                preferred-category: purchased-category,
                accumulated-loyalty-points: (+ (get accumulated-loyalty-points existing-profile) (/ purchase-amount u100))
            }
        )
    )
)

;; Updates merchant sales performance and reputation data
(define-private (update-merchant-tracking (merchant-wallet principal) (new-listings-count uint) (new-sales-count uint) (sales-revenue uint))
    (let ((existing-profile (default-to
            {
                active-listing-count: u0,
                completed-sales-count: u0,
                cumulative-sales-revenue: u0,
                merchant-reputation-rating: u5,
                merchant-registration-block: block-height,
                merchant-account-active: true
            }
            (map-get? merchant-performance { merchant-address: merchant-wallet }))))
        
        (map-set merchant-performance
            { merchant-address: merchant-wallet }
            {
                active-listing-count: (+ (get active-listing-count existing-profile) new-listings-count),
                completed-sales-count: (+ (get completed-sales-count existing-profile) new-sales-count),
                cumulative-sales-revenue: (+ (get cumulative-sales-revenue existing-profile) sales-revenue),
                merchant-reputation-rating: (get merchant-reputation-rating existing-profile),
                merchant-registration-block: (if (is-eq (get active-listing-count existing-profile) u0) 
                              block-height 
                              (get merchant-registration-block existing-profile)),
                merchant-account-active: true
            }
        )
    )
)

;; Updates category-level aggregate performance metrics
(define-private (update-category-aggregates (category-identifier (string-ascii 30)) (new-products-count uint) (new-sales-count uint) (sales-revenue uint) (product-price uint))
    (let ((existing-stats (default-to
            {
                total-products-in-category: u0,
                total-category-sales: u0,
                total-category-revenue: u0,
                category-average-price: u0
            }
            (map-get? category-analytics { category-name: category-identifier }))))
        
        (let ((updated-product-count (+ (get total-products-in-category existing-stats) new-products-count))
              (updated-revenue (+ (get total-category-revenue existing-stats) sales-revenue)))
            
            (map-set category-analytics
                { category-name: category-identifier }
                {
                    total-products-in-category: updated-product-count,
                    total-category-sales: (+ (get total-category-sales existing-stats) new-sales-count),
                    total-category-revenue: updated-revenue,
                    category-average-price: (if (> updated-product-count u0)
                                      (/ updated-revenue updated-product-count)
                                      u0)
                }
            )
        )
    )
)

;; Generates comprehensive sales analytics report for date range
(define-public (generate-sales-analytics-report (start-block-height uint) (end-block-height uint))
    (begin
        (asserts! (or (is-eq tx-sender contract-administrator) (verify-analyst-authorization tx-sender)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (<= start-block-height end-block-height) ERR-INVALID-BLOCK-RANGE)
        (ok (get-marketplace-statistics)))
)

;; Generates detailed customer intelligence and behavior report
(define-public (generate-customer-intelligence-report (customer-wallet principal))
    (begin
        (asserts! (or (is-eq tx-sender contract-administrator) (verify-analyst-authorization tx-sender)) ERR-UNAUTHORIZED-ACCESS)
        (match (map-get? customer-analytics { customer-address: customer-wallet })
            customer-profile
            (ok {
                customer-address: customer-wallet,
                average-transaction-value: (calculate-customer-average-transaction customer-wallet),
                complete-profile: customer-profile
            })
            ERR-LISTING-NOT-FOUND))
)