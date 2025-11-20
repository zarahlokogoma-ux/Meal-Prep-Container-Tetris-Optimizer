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

;; In this simplified version we do not persist leftovers in on-chain
;; maps; instead, we treat creation height as input and derive the
;; state from time.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; SIMPLE HELPERS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-private (compute-state-from-age (age uint))
  (if (<= age FRESH-THRESHOLD)
      STATE-FRESH
      (if (<= age OK-THRESHOLD)
          STATE-OK
          (if (<= age RISKY-THRESHOLD)
              STATE-RISKY
              STATE-SCIENCE))))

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
  (ok true))

(define-public (mark-eaten (leftover-id uint))
  (ok true))

;; Manually advance the state based on current block height, given a
;; creation height supplied by the caller.

(define-public (refresh-state
    (leftover-id uint)
    (created-at uint)
    (label (buff 64))
    (already-eaten bool))
  (ok true))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; READ-ONLY QUERIES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-read-only (get-leftover (leftover-id uint))
  leftover-id)

(define-read-only (get-leftover-state-code (age uint))
  (compute-state-from-age age))

(define-read-only (get-leftover-state-label (age uint))
  (encode-state-label (compute-state-from-age age)))

(define-read-only (estimate-age (age uint))
  age)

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
    (age uint))
  {
    age: age,
    state: (compute-state-from-age age),
    state-label: (encode-state-label (compute-state-from-age age))
  })
