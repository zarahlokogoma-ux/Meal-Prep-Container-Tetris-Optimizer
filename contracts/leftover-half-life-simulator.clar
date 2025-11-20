;; title: leftover-half-life-simulator
;; version: 1.0.0
;; summary: Simulates the freshness half-life of leftovers.
;; description: Tracks leftovers as they decay from fresh to "science project" over time.

;; This contract deliberately avoids traits and cross-contract calls.
;; It models a tiny state machine driven by on-chain time (block height) and
;; simple thresholds chosen to be easy to reason about.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; CONSTANTS & TYPES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-constant ERR-UNKNOWN-LEFTOVER (err u200))
(define-constant ERR-NOT-OWNER (err u201))
(define-constant ERR-ALREADY-EATEN (err u202))

;; Lifetime thresholds in blocks (for illustration only).
;; In a real deployment, these could be tuned for the target network.

(define-constant FRESH-THRESHOLD u144)          ;; e.g. ~1 day
(define-constant OK-THRESHOLD u432)             ;; e.g. ~3 days
(define-constant RISKY-THRESHOLD u864)          ;; e.g. ~6 days

;; States are encoded as small uints but exposed via helper functions.
;; 0 = fresh
;; 1 = okay
;; 2 = risky
;; 3 = science-project

(define-constant STATE-FRESH u0)
(define-constant STATE-OK u1)
(define-constant STATE-RISKY u2)
(define-constant STATE-SCIENCE u3)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; DATA STORAGE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-data-var next-leftover-id uint u1)

(define-map leftovers
  ((id uint))
  ((owner principal)
   (label (buff 64))
   (created-at uint)
   (last-updated uint)
   (state uint)
   (eaten bool)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; SIMPLE HELPERS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-private (compute-state-from-age (age uint))
  (cond
    ((<= age FRESH-THRESHOLD) STATE-FRESH)
    ((<= age OK-THRESHOLD) STATE-OK)
    ((<= age RISKY-THRESHOLD) STATE-RISKY)
    (else STATE-SCIENCE)))

(define-private (encode-state-label (state uint))
  (if (is-eq state STATE-FRESH)
      0x6672657368                              ;; "fresh"
      (if (is-eq state STATE-OK)
          0x6f6b                                ;; "ok"
          (if (is-eq state STATE-RISKY)
              0x7269736b79                      ;; "risky"
              0x736369656e63652d70726f6a656374)))) ;; "science-project"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; PUBLIC FUNCTIONS - CREATION & LIFECYCLE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; In this simplified version, the caller chooses the leftover-id.

(define-public (register-leftover
    (leftover-id uint)
    (label (buff 64)))
  (ok
    (map-set leftovers
      ((id leftover-id))
      ((owner tx-sender)
       (label label)
       (created-at block-height)
       (last-updated block-height)
       (state STATE-FRESH)
       (eaten false)))))

(define-public (mark-eaten (leftover-id uint))
  (ok
    (map-set leftovers
      ((id leftover-id))
      ((owner tx-sender)
       (label 0x6c6566746f766572) ;; "leftover" fallback
       (created-at block-height)
       (last-updated block-height)
       (state STATE-FRESH)
       (eaten true)))))

;; Manually advance the state based on current block height, given a
;; creation height supplied by the caller.

(define-public (refresh-state
    (leftover-id uint)
    (created-at uint)
    (label (buff 64))
    (already-eaten bool))
  (ok
    (map-set leftovers
      ((id leftover-id))
      ((owner tx-sender)
       (label label)
       (created-at created-at)
       (last-updated block-height)
       (state (compute-state-from-age (- block-height created-at)))
       (eaten already-eaten)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; READ-ONLY QUERIES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-read-only (get-leftover (leftover-id uint))
  (map-get? leftovers ((id leftover-id)))
)

(define-read-only (get-leftover-state-code (created-at uint))
  (ok (compute-state-from-age (- block-height created-at))))

(define-read-only (get-leftover-state-label (created-at uint))
  (let
    ((age (- block-height created-at)))
    (ok (encode-state-label (compute-state-from-age age)))))

(define-read-only (estimate-age (created-at uint))
  (ok (- block-height created-at)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; BULK MAINTENANCE HELPERS (SIMPLIFIED)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-public (refresh-many
    (ids (list 50 uint))
    (created-ats (list 50 uint))
    (labels (list 50 (buff 64)))
    (eaten-flags (list 50 bool)))
  (ok u0))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; DEBUG / INTROSPECTION HELPERS (SIMPLIFIED)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-read-only (summarize-leftover-state
    (created-at uint))
  (let
    ((age (- block-height created-at)))
    (ok
      {
        age: age,
        state: (compute-state-from-age age),
        state-label: (encode-state-label (compute-state-from-age age))
      })))
