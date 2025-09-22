;; title: project-compliance
;; version: 1.0.0
;; summary: Building project material compliance verification
;; description: Track project-level materials and compliance status (no cross-contract calls).

;; ============================================================
;; Project Compliance (no traits, no cross-contract calls)
;; ============================================================

;; ------------------------
;; Errors
;; ------------------------
(define-constant err-unauthorized (err u200))
(define-constant err-project-exists (err u201))
(define-constant err-project-missing (err u202))
(define-constant err-empty (err u203))
(define-constant err-bad-id (err u204))

(define-constant PROJ-ID-LEN u32)

;; ------------------------
;; Storage
;; ------------------------
(define-map projects
  { id: (buff 32) }
  {
    owner: principal,
    name: (string-ascii 64),
    location: (string-ascii 64),
    compliant: bool
  }
)

(define-map project-materials
  { id: (buff 32), idx: uint }
  {
    material-id: (buff 32),
    declared-certified: bool,
    declared-by: principal
  }
)

(define-map project-material-count
  { id: (buff 32) }
  { count: uint }
)

;; ------------------------
;; Helpers
;; ------------------------
(define-private (assert-proj-id (pid (buff 32)))
  (if (is-eq (len pid) PROJ-ID-LEN)
      (ok true)
      err-bad-id)
)

(define-private (nonempty64 (s (string-ascii 64)))
  (>= (len s) u1)
)

(define-private (get-pcount (pid (buff 32)))
  (match (map-get? project-material-count { id: pid })
    e (get count e)
    u0
  )
)

(define-private (require-owner (pid (buff 32)))
  (match (map-get? projects { id: pid })
    p (if (is-eq tx-sender (get owner p)) (ok true) err-unauthorized)
    err-project-missing
  )
)

;; ------------------------
;; Read-only APIs
;; ------------------------
(define-read-only (get-project (pid (buff 32)))
  (map-get? projects { id: pid })
)

(define-read-only (is-compliant (pid (buff 32)))
  (match (map-get? projects { id: pid })
    p (some (get compliant p))
    none
  )
)

(define-read-only (material-count (pid (buff 32)))
  (get-pcount pid)
)

(define-read-only (get-material-at (pid (buff 32)) (idx uint))
  (map-get? project-materials { id: pid, idx: idx })
)

;; ------------------------
;; Public entrypoints
;; ------------------------
(define-public (register-project
    (pid (buff 32))
    (name (string-ascii 64))
    (location (string-ascii 64))
  )
  (begin
    (try! (assert-proj-id pid))
    (if (is-some (map-get? projects { id: pid }))
        err-project-exists
        (if (not (nonempty64 name)) err-empty
          (if (not (nonempty64 location)) err-empty
            (begin
              (map-set projects { id: pid }
                {
                  owner: tx-sender,
                  name: name,
                  location: location,
                  compliant: false
                }
              )
              (ok true)
            )
          )
        )
    )
  )
)

(define-public (declare-material-use
    (pid (buff 32))
    (mid (buff 32))
    (declared-certified bool)
  )
  (begin
    (try! (assert-proj-id pid))
    (let ((cnt (get-pcount pid)))
      (begin
        (map-set project-materials { id: pid, idx: cnt }
          {
            material-id: mid,
            declared-certified: declared-certified,
            declared-by: tx-sender
          }
        )
        (map-set project-material-count { id: pid } { count: (+ cnt u1) })
        (ok cnt)
      )
    )
  )
)

(define-public (set-material-status
    (pid (buff 32))
    (idx uint)
    (declared-certified bool)
  )
  (begin
    (try! (require-owner pid))
    (match (map-get? project-materials { id: pid, idx: idx })
      entry (begin
              (map-set project-materials { id: pid, idx: idx }
                {
                  material-id: (get material-id entry),
                  declared-certified: declared-certified,
                  declared-by: (get declared-by entry)
                }
              )
              (ok true)
            )
      err-project-missing
    )
  )
)

(define-public (finalize-compliance (pid (buff 32)))
  (begin
    (try! (require-owner pid))
    (match (map-get? projects { id: pid })
      p (begin
          (map-set projects { id: pid }
            {
              owner: (get owner p),
              name: (get name p),
              location: (get location p),
              compliant: true
            }
          )
          (ok true)
        )
      err-project-missing
    )
  )
)
