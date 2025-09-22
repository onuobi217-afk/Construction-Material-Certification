;; title: material-testing
;; version: 1.0.0
;; summary: Construction material quality testing and certification
;; description: Register materials, append test records, and manage certification flags (no cross-contract calls).

;; ============================================================
;; Material Testing (no traits, no cross-contract calls)
;; ============================================================

;; ------------------------
;; Errors
;; ------------------------
(define-constant err-unauthorized (err u100))
(define-constant err-already-registered (err u101))
(define-constant err-not-found (err u102))
(define-constant err-bad-id (err u103))
(define-constant err-empty (err u104))

(define-constant MAT-ID-LEN u32)

;; ------------------------
;; Storage
;; ------------------------
(define-map materials
  { id: (buff 32) }
  {
    owner: principal,
    name: (string-ascii 64),
    category: (string-ascii 32),
    batch: (string-ascii 32),
    manufactured-year: uint,
    certified: bool
  }
)

(define-map tests
  { id: (buff 32), idx: uint }
  {
    code: (string-ascii 16),
    value: uint,
    units: (string-ascii 16),
    note: (string-ascii 128),
    submitted-by: principal
  }
)

(define-map test-count
  { id: (buff 32) }
  { count: uint }
)

(define-data-var total-materials uint u0)

;; ------------------------
;; Helpers
;; ------------------------
(define-private (assert-id (mid (buff 32)))
  (if (is-eq (len mid) MAT-ID-LEN)
      (ok true)
      err-bad-id)
)

(define-private (nonempty32 (s (string-ascii 32)))
  (>= (len s) u1)
)

(define-private (nonempty64 (s (string-ascii 64)))
  (>= (len s) u1)
)

(define-private (get-count (mid (buff 32)))
  (match (map-get? test-count { id: mid })
    entry (get count entry)
    u0
  )
)

(define-read-only (get-material (mid (buff 32)))
  (map-get? materials { id: mid })
)

(define-read-only (is-certified (mid (buff 32)))
  (match (map-get? materials { id: mid })
    m (some (get certified m))
    none
  )
)

(define-read-only (test-total (mid (buff 32)))
  (get-count mid)
)

(define-read-only (get-test (mid (buff 32)) (idx uint))
  (map-get? tests { id: mid, idx: idx })
)

(define-private (require-owner (mid (buff 32)))
  (match (map-get? materials { id: mid })
    m (if (is-eq tx-sender (get owner m)) (ok true) err-unauthorized)
    err-not-found
  )
)

(define-private (valid-year (y uint))
  (let ((min u1900) (max u2100)) (and (>= y min) (<= y max)))
)

;; ------------------------
;; Public entrypoints
;; ------------------------
(define-public (register-material
    (mid (buff 32))
    (name (string-ascii 64))
    (category (string-ascii 32))
    (batch (string-ascii 32))
    (manufactured-year uint)
  )
  (begin
    (try! (assert-id mid))
    (if (is-some (map-get? materials { id: mid }))
        err-already-registered
        (if (not (nonempty64 name)) err-empty
          (if (not (nonempty32 category)) err-empty
            (if (not (nonempty32 batch)) err-empty
              (if (not (valid-year manufactured-year)) err-empty
                (begin
                  (map-set materials { id: mid }
                    {
                      owner: tx-sender,
                      name: name,
                      category: category,
                      batch: batch,
                      manufactured-year: manufactured-year,
                      certified: false
                    }
                  )
                  (var-set total-materials (+ (var-get total-materials) u1))
                  (ok true)
                )
              )
            )
          )
        )
    )
  )
)

(define-public (submit-test
    (mid (buff 32))
    (code (string-ascii 16))
    (value uint)
    (units (string-ascii 16))
    (note (string-ascii 128))
  )
  (begin
    (try! (assert-id mid))
    (if (<= (len code) u0) err-empty
      (if (<= (len units) u0) err-empty
        (let ((cnt (get-count mid)))
          (begin
            (map-set tests { id: mid, idx: cnt }
              {
                code: code,
                value: value,
                units: units,
                note: note,
                submitted-by: tx-sender
              }
            )
            (map-set test-count { id: mid } { count: (+ cnt u1) })
            (ok cnt)
          )
        )
      )
    )
  )
)

(define-public (certify-material (mid (buff 32)))
  (begin
    (try! (assert-id mid))
    (try! (require-owner mid))
    (match (map-get? materials { id: mid })
      m (begin
          (map-set materials { id: mid }
            {
              owner: (get owner m),
              name: (get name m),
              category: (get category m),
              batch: (get batch m),
              manufactured-year: (get manufactured-year m),
              certified: true
            }
          )
          (ok true)
        )
      err-not-found
    )
  )
)

(define-public (revoke-certification (mid (buff 32)))
  (begin
    (try! (assert-id mid))
    (try! (require-owner mid))
    (match (map-get? materials { id: mid })
      m (begin
          (map-set materials { id: mid }
            {
              owner: (get owner m),
              name: (get name m),
              category: (get category m),
              batch: (get batch m),
              manufactured-year: (get manufactured-year m),
              certified: false
            }
          )
          (ok true)
        )
      err-not-found
    )
  )
)

(define-read-only (total-registered)
  (var-get total-materials)
)
