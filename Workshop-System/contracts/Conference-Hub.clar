;; COMMUNITY EVENT HUB - DECENTRALIZED EVENT COORDINATION PLATFORM SMART CONTRACT
;;
;; A trustless blockchain-based platform for community event management that enables
;; transparent event creation, automated participant registration, decentralized payment
;; processing, and real-time capacity tracking. Built on Stacks blockchain for
;; maximum transparency and community autonomy in event coordination.
;; 
;; Key Capabilities:
;; - Trustless event creation and lifecycle management
;; - Automated participant registration with smart capacity controls
;; - Integrated micropayment system for event fees
;; - Real-time attendance monitoring and analytics
;; - Decentralized event administration with organizer permissions
;; - Community-driven event discovery and participation

;; GLOBAL STATE VARIABLES

;; Counter for generating unique event identifiers
(define-data-var global-event-counter uint u0)

;; DATA STORAGE STRUCTURES

;; Primary event information repository
(define-map community-event-details
    uint ;; unique-event-identifier
    {
        event-creator: principal,
        event-title: (string-ascii 100),
        event-summary: (string-ascii 500),
        venue-address: (string-ascii 200),
        scheduled-time: uint,
        participant-limit: uint,
        registration-fee-micro-stx: uint,
        event-status-active: bool
    }
)

;; Participant enrollment tracking system
(define-map attendee-registration-records
    { unique-event-id: uint, registered-user: principal }
    bool
)

;; Live participant count tracker
(define-map current-participant-totals
    uint ;; unique-event-identifier
    uint ;; registered-participant-count
)

;; ERROR CODE DEFINITIONS

(define-constant ERR-EVENT-NOT-FOUND u100)
(define-constant ERR-UNAUTHORIZED-ACCESS u101)
(define-constant ERR-EVENT-ALREADY-EXISTS u102)
(define-constant ERR-CAPACITY-EXCEEDED u103)
(define-constant ERR-ALREADY-REGISTERED u104)
(define-constant ERR-PAYMENT-FAILED u105)
(define-constant ERR-EVENT-INACTIVE u106)
(define-constant ERR-INVALID-TITLE u107)
(define-constant ERR-INVALID-DESCRIPTION u108)
(define-constant ERR-INVALID-LOCATION u109)
(define-constant ERR-INVALID-TIMESTAMP u110)
(define-constant ERR-INVALID-CAPACITY u111)
(define-constant ERR-INVALID-FEE u112)
(define-constant ERR-INVALID-EVENT-ID u113)
(define-constant ERR-NOT-REGISTERED u114)

;; SYSTEM CONFIGURATION

(define-constant MINIMUM-ATTENDEE-LIMIT u1)
(define-constant MAXIMUM-ATTENDEE-LIMIT u1000)

;; VALIDATION HELPER FUNCTIONS

;; Validates that a string contains meaningful content
(define-private (string-has-content (input-text (string-ascii 500)))
    (> (len input-text) u0)
)

;; Verifies event identifier exists in the system
(define-private (event-identifier-exists (event-id uint))
    (< event-id (var-get global-event-counter))
)

;; Confirms timestamp is in the future
(define-private (timestamp-is-future (target-timestamp uint))
    (match (get-block-info? time u0)
        current-blockchain-time (> target-timestamp current-blockchain-time)
        false
    )
)

;; Validates participant capacity within system limits
(define-private (capacity-within-bounds (proposed-capacity uint))
    (and 
        (>= proposed-capacity MINIMUM-ATTENDEE-LIMIT)
        (<= proposed-capacity MAXIMUM-ATTENDEE-LIMIT)
    )
)

;; Validates fee amount (currently accepts all values)
(define-private (fee-amount-valid (fee-in-micro-stx uint))
    true
)

;; DATA RETRIEVAL UTILITIES

;; Safely retrieves event information with error handling
(define-private (fetch-event-details (event-id uint))
    (match (map-get? community-event-details event-id)
        retrieved-event-info (ok retrieved-event-info)
        (err ERR-EVENT-NOT-FOUND)
    )
)

;; Verifies if user has organizer privileges for event
(define-private (user-is-event-creator (event-id uint) (checking-user principal))
    (match (fetch-event-details event-id)
        success-data (is-eq checking-user (get event-creator success-data))
        error-data false
    )
)

;; Retrieves current registered participant count
(define-private (fetch-registered-count (event-id uint))
    (default-to u0 (map-get? current-participant-totals event-id))
)

;; CORE EVENT MANAGEMENT

;; Creates new community event with comprehensive validation
(define-public (establish-community-event 
    (event-title (string-ascii 100))
    (event-summary (string-ascii 500))
    (venue-address (string-ascii 200))
    (scheduled-time uint)
    (participant-limit uint)
    (registration-fee-micro-stx uint)
)
    (let 
        (
            (assigned-event-id (var-get global-event-counter))
        )
        ;; Comprehensive input validation
        (asserts! (string-has-content event-title) (err ERR-INVALID-TITLE))
        (asserts! (string-has-content event-summary) (err ERR-INVALID-DESCRIPTION))
        (asserts! (string-has-content venue-address) (err ERR-INVALID-LOCATION))
        (asserts! (timestamp-is-future scheduled-time) (err ERR-INVALID-TIMESTAMP))
        (asserts! (capacity-within-bounds participant-limit) (err ERR-INVALID-CAPACITY))
        (asserts! (fee-amount-valid registration-fee-micro-stx) (err ERR-INVALID-FEE))
        
        ;; Increment global event counter
        (var-set global-event-counter (+ assigned-event-id u1))
        
        ;; Store comprehensive event data
        (map-set community-event-details assigned-event-id {
            event-creator: tx-sender,
            event-title: event-title,
            event-summary: event-summary,
            venue-address: venue-address,
            scheduled-time: scheduled-time,
            participant-limit: participant-limit,
            registration-fee-micro-stx: registration-fee-micro-stx,
            event-status-active: true
        })
        
        ;; Initialize participant counter
        (map-set current-participant-totals assigned-event-id u0)
        
        (ok assigned-event-id)
    )
)

;; Modifies existing event parameters (creator-only access)
(define-public (modify-event-details 
    (target-event-id uint)
    (updated-title (string-ascii 100))
    (updated-summary (string-ascii 500))
    (updated-venue (string-ascii 200))
    (updated-schedule uint)
    (updated-capacity uint)
    (updated-fee uint)
)
    (let
        (
            (existing-event-data (unwrap! (fetch-event-details target-event-id) (err ERR-EVENT-NOT-FOUND)))
            (current-registered-count (fetch-registered-count target-event-id))
        )
        ;; Authorization and validation checks
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (asserts! (user-is-event-creator target-event-id tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
        (asserts! (string-has-content updated-title) (err ERR-INVALID-TITLE))
        (asserts! (string-has-content updated-summary) (err ERR-INVALID-DESCRIPTION))
        (asserts! (string-has-content updated-venue) (err ERR-INVALID-LOCATION))
        (asserts! (timestamp-is-future updated-schedule) (err ERR-INVALID-TIMESTAMP))
        (asserts! (capacity-within-bounds updated-capacity) (err ERR-INVALID-CAPACITY))
        (asserts! (fee-amount-valid updated-fee) (err ERR-INVALID-FEE))
        (asserts! (>= updated-capacity current-registered-count) (err ERR-CAPACITY-EXCEEDED))
        
        ;; Apply updates while preserving creator and status
        (map-set community-event-details target-event-id {
            event-creator: (get event-creator existing-event-data),
            event-title: updated-title,
            event-summary: updated-summary,
            venue-address: updated-venue,
            scheduled-time: updated-schedule,
            participant-limit: updated-capacity,
            registration-fee-micro-stx: updated-fee,
            event-status-active: (get event-status-active existing-event-data)
        })
        
        (ok true)
    )
)

;; Suspends event registration (creator-only)
(define-public (suspend-event-registration (target-event-id uint))
    (let
        (
            (existing-event-data (unwrap! (fetch-event-details target-event-id) (err ERR-EVENT-NOT-FOUND)))
        )
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (asserts! (user-is-event-creator target-event-id tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
        
        ;; Update event status to inactive
        (map-set community-event-details target-event-id 
            (merge existing-event-data { event-status-active: false })
        )
        
        (ok true)
    )
)

;; Resumes event registration (creator-only)
(define-public (resume-event-registration (target-event-id uint))
    (let
        (
            (existing-event-data (unwrap! (fetch-event-details target-event-id) (err ERR-EVENT-NOT-FOUND)))
        )
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (asserts! (user-is-event-creator target-event-id tx-sender) (err ERR-UNAUTHORIZED-ACCESS))
        
        ;; Update event status to active
        (map-set community-event-details target-event-id 
            (merge existing-event-data { event-status-active: true })
        )
        
        (ok true)
    )
)

;; PARTICIPANT REGISTRATION SYSTEM

;; Enrolls participant in event with automated payment processing
(define-public (join-community-event (target-event-id uint))
    (let 
        (
            (event-information (unwrap! (fetch-event-details target-event-id) (err ERR-EVENT-NOT-FOUND)))
            (current-attendee-count (fetch-registered-count target-event-id))
            (participant-registration-key { unique-event-id: target-event-id, registered-user: tx-sender })
        )
        ;; Registration eligibility validation
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (asserts! (get event-status-active event-information) (err ERR-EVENT-INACTIVE))
        (asserts! (< current-attendee-count (get participant-limit event-information)) (err ERR-CAPACITY-EXCEEDED))
        (asserts! (is-none (map-get? attendee-registration-records participant-registration-key)) (err ERR-ALREADY-REGISTERED))
        
        ;; Handle fee payment if required
        (if (> (get registration-fee-micro-stx event-information) u0)
            (unwrap! (stx-transfer? (get registration-fee-micro-stx event-information) tx-sender (get event-creator event-information)) 
                     (err ERR-PAYMENT-FAILED))
            true
        )
        
        ;; Finalize participant enrollment
        (map-set attendee-registration-records participant-registration-key true)
        (map-set current-participant-totals target-event-id (+ current-attendee-count u1))
        
        (ok true)
    )
)

;; Removes participant from event registration
(define-public (leave-community-event (target-event-id uint))
    (let
        (
            (event-information (unwrap! (fetch-event-details target-event-id) (err ERR-EVENT-NOT-FOUND)))
            (participant-registration-key { unique-event-id: target-event-id, registered-user: tx-sender })
            (current-attendee-count (fetch-registered-count target-event-id))
        )
        ;; Unregistration validation
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (asserts! (is-some (map-get? attendee-registration-records participant-registration-key)) (err ERR-NOT-REGISTERED))
        (asserts! (> current-attendee-count u0) (err ERR-EVENT-NOT-FOUND))
        
        ;; Process unregistration
        (map-delete attendee-registration-records participant-registration-key)
        (map-set current-participant-totals target-event-id (- current-attendee-count u1))
        
        ;; Note: Automated refund system not implemented in current version
        (ok true)
    )
)

;; PUBLIC QUERY INTERFACE

;; Retrieves comprehensive event information
(define-read-only (query-event-information (target-event-id uint))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (fetch-event-details target-event-id)
    )
)

;; Verifies participant enrollment status
(define-read-only (check-participant-enrollment (target-event-id uint) (participant-address principal))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (ok (default-to false 
            (map-get? attendee-registration-records { unique-event-id: target-event-id, registered-user: participant-address })
        ))
    )
)

;; Returns current enrollment count
(define-read-only (query-enrollment-count (target-event-id uint))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (ok (fetch-registered-count target-event-id))
    )
)

;; Confirms event creator permissions
(define-read-only (verify-event-creator (target-event-id uint) (potential-creator principal))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (ok (user-is-event-creator target-event-id potential-creator))
    )
)

;; Checks event registration availability
(define-read-only (query-registration-status (target-event-id uint))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (match (map-get? community-event-details target-event-id)
            event-data (ok (get event-status-active event-data))
            (err ERR-EVENT-NOT-FOUND)
        )
    )
)

;; Validates event existence
(define-read-only (confirm-event-exists (target-event-id uint))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (ok (is-some (map-get? community-event-details target-event-id)))
    )
)

;; Calculates remaining event capacity
(define-read-only (query-remaining-capacity (target-event-id uint))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (match (map-get? community-event-details target-event-id)
            event-data 
            (ok (- (get participant-limit event-data) (fetch-registered-count target-event-id)))
            (err ERR-EVENT-NOT-FOUND)
        )
    )
)

;; Returns platform-wide event count
(define-read-only (query-platform-event-total)
    (ok (var-get global-event-counter))
)

;; Provides comprehensive event analytics
(define-read-only (generate-event-analytics (target-event-id uint))
    (begin
        (asserts! (event-identifier-exists target-event-id) (err ERR-INVALID-EVENT-ID))
        (match (map-get? community-event-details target-event-id)
            event-data 
            (let
                (
                    (enrolled-participants (fetch-registered-count target-event-id))
                    (maximum-capacity (get participant-limit event-data))
                )
                (ok {
                    enrolled-participants: enrolled-participants,
                    maximum-capacity: maximum-capacity,
                    remaining-spots: (- maximum-capacity enrolled-participants),
                    registration-full: (is-eq enrolled-participants maximum-capacity),
                    registration-active: (get event-status-active event-data)
                })
            )
            (err ERR-EVENT-NOT-FOUND)
        )
    )
)