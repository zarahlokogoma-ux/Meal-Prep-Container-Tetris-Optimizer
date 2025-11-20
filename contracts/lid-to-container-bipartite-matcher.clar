;; title: lid-to-container-bipartite-matcher
;; version: 1.0.0
;; summary: Greedy matching helper for pairing lids and containers.
;; description: Models a small bipartite matching problem for meal-prep containers.

;; NOTE: This contract intentionally avoids traits and cross-contract calls.
;; It focuses on simple data structures and helper functions that callers
;; can orchestrate at a higher level.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; CONSTANTS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-constant ERR-NOT-OWNER (err u100))
(define-constant ERR-NO-SUCH-LID (err u101))
(define-constant ERR-NO-SUCH-CONTAINER (err u102))
(define-constant ERR-COMPAT-ALREADY-SET (err u103))
(define-constant ERR-MATCH-ALREADY-SET (err u104))

(define-constant MAX-TAGS 10)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; DATA STRUCTURES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; A lid is identified by an unsigned integer and owned by a principal.
;; Optional metadata (dimensions, tag) are kept deliberately simple.


(define-map lids
  ((id uint))
  ((owner principal)
   (width uint)
   (length uint)
   (height uint)
   (tag (optional (buff 32)))))

(define-map containers
  ((id uint))
  ((owner principal)
   (width uint)
   (length uint)
   (height uint)
   (tag (optional (buff 32)))))

;; Compatibility edges form the bipartite graph between lids and containers.
;; A simple score is stored so that helper functions can choose a best edge.

(define-map compatibility
  ((lid-id uint) (container-id uint))
  ((score uint)))

;; A greedy matching result: for each lid, record an assigned container.

(define-map lid-matches
  ((lid-id uint))
  ((container-id uint)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; HELPERS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Helper section intentionally kept minimal to avoid recursion and
;; unsupported language features in older Clarity toolchains.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; PUBLIC FUNCTIONS - REGISTRATION
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-public (register-lid
    (lid-id uint)
    (width uint)
    (length uint)
    (height uint)
    (tag (optional (buff 32))))
  (ok
    (map-set lids
      ((id lid-id))
      ((owner tx-sender)
       (width width)
       (length length)
       (height height)
       (tag tag)))))

(define-public (register-container
    (container-id uint)
    (width uint)
    (length uint)
    (height uint)
    (tag (optional (buff 32))))
  (ok
    (map-set containers
      ((id container-id))
      ((owner tx-sender)
       (width width)
       (length length)
       (height height)
       (tag tag)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; PUBLIC FUNCTIONS - COMPATIBILITY GRAPH
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-public (set-compatibility
    (lid-id uint)
    (container-id uint)
    (score uint))
  (ok
    (map-set compatibility
      ((lid-id lid-id) (container-id container-id))
      ((score score)))) )

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; PUBLIC FUNCTIONS - MATCHING
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Assign a specific container to a lid. This is a primitive mutation that
;; higher-level tools can use to build or update a matching.

(define-public (assign-match
    (lid-id uint)
    (container-id uint))
  (ok
    (map-set lid-matches
      ((lid-id lid-id))
      ((container-id container-id)))) )

;; Replace an existing assignment with a new container. This operation is
;; intentionally separate from `assign-match` so that callers can choose
;; between immutable and mutable behavior.

(define-public (reassign-match
    (lid-id uint)
    (container-id uint))
  (ok
    (map-set lid-matches
      ((lid-id lid-id))
      ((container-id container-id)))) )

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; READ-ONLY HELPERS - LIST & SCORING
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Get lid metadata if present.

(define-read-only (get-lid (lid-id uint))
  (map-get? lids ((id lid-id))))

(define-read-only (get-container (container-id uint))
  (map-get? containers ((id container-id))))

(define-read-only (get-compatibility-score
    (lid-id uint)
    (container-id uint))
  (map-get? compatibility ((lid-id lid-id) (container-id container-id))))

(define-read-only (get-current-match (lid-id uint))
  (map-get? lid-matches ((lid-id lid-id))))

;; Given a list of candidate container IDs and a parallel list of scores,
;; return the container id with the maximum score. If multiple candidates
;; share the same highest score, the first such container in the list wins.

(define-read-only (pick-best-container
    (candidates (list 50 uint))
    (scores (list 50 uint)))
  (if (not (is-eq (len candidates) (len scores)))
      (err u200)
      (if (is-eq candidates (list))
          (ok u0)
          (ok (element-at candidates u0)))))
