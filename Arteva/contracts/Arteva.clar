;; Arteva - Decentralized Creative Community Curation Protocol
;; A smart contract for managing art curation and community decisions through creative staking

;; Constants
(define-constant gallery-curator tx-sender)
(define-constant err-curator-only (err u400))
(define-constant err-artist-not-registered (err u401))
(define-constant err-insufficient-creativity-tokens (err u402))
(define-constant err-artist-already-exists (err u403))
(define-constant err-invalid-token-count (err u404))
(define-constant err-exhibition-closed (err u405))
(define-constant err-critique-already-given (err u406))
(define-constant err-not-active-artist (err u407))

;; Data Variables
(define-data-var total-creativity-tokens uint u0)
(define-data-var exhibition-counter uint u0)
(define-data-var community-consensus-threshold uint u70) ;; 70% community consensus threshold

;; Data Maps
(define-map community-artists 
    principal 
    {
        creativity-tokens: uint,
        artistic-merit: uint,
        last-creation-block: uint,
        is-active: bool
    }
)

(define-map art-exhibitions 
    uint 
    {
        lead-artist: principal,
        exhibition-title: (string-ascii 100),
        artistic-vision: (string-utf8 500),
        appreciation-votes: uint,
        criticism-votes: uint,
        closing-block: uint,
        curated: bool,
        art-medium: (string-ascii 20)
    }
)

(define-map community-critiques 
    {exhibition-id: uint, critic: principal}
    {appreciation: bool, creative-influence: uint}
)

(define-map artistic-merit-scores
    principal
    {
        merit: uint,
        last-updated: uint,
        creative-contributions: uint
    }
)

;; Read-only functions
(define-read-only (get-artist-profile (artist principal))
    (map-get? community-artists artist)
)

(define-read-only (get-art-exhibition (exhibition-id uint))
    (map-get? art-exhibitions exhibition-id)
)

(define-read-only (get-community-critique (exhibition-id uint) (critic principal))
    (map-get? community-critiques {exhibition-id: exhibition-id, critic: critic})
)

(define-read-only (get-artistic-merit (artist principal))
    (map-get? artistic-merit-scores artist)
)

(define-read-only (get-total-creativity-tokens)
    (var-get total-creativity-tokens)
)

(define-read-only (get-exhibition-count)
    (var-get exhibition-counter)
)

(define-read-only (calculate-creative-influence (artist principal))
    (let ((artist-data (unwrap! (map-get? community-artists artist) u0)))
        (* (get creativity-tokens artist-data) (get artistic-merit artist-data))
    )
)

(define-read-only (is-exhibition-open (exhibition-id uint))
    (match (map-get? art-exhibitions exhibition-id)
        exhibition (< stacks-block-height (get closing-block exhibition))
        false
    )
)

;; Public functions
(define-public (invest-creativity-tokens (tokens uint))
    (let ((current-balance (stx-get-balance tx-sender))
          (existing-artist (default-to {creativity-tokens: u0, artistic-merit: u50, last-creation-block: stacks-block-height, is-active: false}
                                    (map-get? community-artists tx-sender))))
        (asserts! (>= current-balance tokens) err-insufficient-creativity-tokens)
        (asserts! (> tokens u0) err-invalid-token-count)
        
        (try! (stx-transfer? tokens tx-sender (as-contract tx-sender)))
        
        (map-set community-artists tx-sender 
            {
                creativity-tokens: (+ (get creativity-tokens existing-artist) tokens),
                artistic-merit: (get artistic-merit existing-artist),
                last-creation-block: stacks-block-height,
                is-active: true
            }
        )
        
        (var-set total-creativity-tokens (+ (var-get total-creativity-tokens) tokens))
        
        ;; Initialize artistic merit if new artist
        (if (is-eq (get creativity-tokens existing-artist) u0)
            (map-set artistic-merit-scores tx-sender 
                {merit: u50, last-updated: stacks-block-height, creative-contributions: u0})
            true
        )
        
        (ok tokens)
    )
)

(define-public (divest-creativity-tokens (tokens uint))
    (let ((artist-data (unwrap! (map-get? community-artists tx-sender) err-artist-not-registered)))
        (asserts! (>= (get creativity-tokens artist-data) tokens) err-insufficient-creativity-tokens)
        (asserts! (> tokens u0) err-invalid-token-count)
        
        (try! (as-contract (stx-transfer? tokens tx-sender tx-sender)))
        
        (let ((remaining-tokens (- (get creativity-tokens artist-data) tokens)))
            (if (is-eq remaining-tokens u0)
                (map-delete community-artists tx-sender)
                (map-set community-artists tx-sender 
                    (merge artist-data {creativity-tokens: remaining-tokens})
                )
            )
        )
        
        (var-set total-creativity-tokens (- (var-get total-creativity-tokens) tokens))
        (ok tokens)
    )
)

(define-public (propose-art-exhibition (exhibition-title (string-ascii 100)) 
                               (artistic-vision (string-utf8 500))
                               (art-medium (string-ascii 20))
                               (exhibition-duration uint))
    (let ((exhibition-id (+ (var-get exhibition-counter) u1))
          (artist-data (unwrap! (map-get? community-artists tx-sender) err-not-active-artist)))
        
        (asserts! (get is-active artist-data) err-not-active-artist)
        (asserts! (> (get creativity-tokens artist-data) u600) err-insufficient-creativity-tokens) ;; Minimum tokens to propose
        
        (map-set art-exhibitions exhibition-id 
            {
                lead-artist: tx-sender,
                exhibition-title: exhibition-title,
                artistic-vision: artistic-vision,
                appreciation-votes: u0,
                criticism-votes: u0,
                closing-block: (+ stacks-block-height exhibition-duration),
                curated: false,
                art-medium: art-medium
            }
        )
        
        (var-set exhibition-counter exhibition-id)
        (ok exhibition-id)
    )
)

(define-public (submit-community-critique (exhibition-id uint) (appreciate bool))
    (let ((exhibition-data (unwrap! (map-get? art-exhibitions exhibition-id) err-artist-not-registered))
          (artist-data (unwrap! (map-get? community-artists tx-sender) err-not-active-artist))
          (creative-influence (calculate-creative-influence tx-sender))
          (critique-key {exhibition-id: exhibition-id, critic: tx-sender}))
        
        (asserts! (get is-active artist-data) err-not-active-artist)
        (asserts! (< stacks-block-height (get closing-block exhibition-data)) err-exhibition-closed)
        (asserts! (is-none (map-get? community-critiques critique-key)) err-critique-already-given)
        
        (map-set community-critiques critique-key {appreciation: appreciate, creative-influence: creative-influence})
        
        (if appreciate
            (map-set art-exhibitions exhibition-id 
                (merge exhibition-data {appreciation-votes: (+ (get appreciation-votes exhibition-data) creative-influence)}))
            (map-set art-exhibitions exhibition-id 
                (merge exhibition-data {criticism-votes: (+ (get criticism-votes exhibition-data) creative-influence)}))
        )
        
        ;; Update artistic merit for community participation
        (elevate-artistic-merit tx-sender u6)
        (ok true)
    )
)

(define-public (finalize-exhibition-curation (exhibition-id uint))
    (let ((exhibition-data (unwrap! (map-get? art-exhibitions exhibition-id) err-artist-not-registered)))
        (asserts! (>= stacks-block-height (get closing-block exhibition-data)) err-exhibition-closed)
        (asserts! (not (get curated exhibition-data)) err-artist-already-exists)
        
        (let ((total-critiques (+ (get appreciation-votes exhibition-data) (get criticism-votes exhibition-data)))
              (appreciation-percentage (if (> total-critiques u0) 
                               (/ (* (get appreciation-votes exhibition-data) u100) total-critiques) 
                               u0)))
            
            (map-set art-exhibitions exhibition-id 
                (merge exhibition-data {curated: true}))
            
            ;; If exhibition appreciated, boost lead artist merit
            (if (>= appreciation-percentage (var-get community-consensus-threshold))
                (begin
                    (elevate-artistic-merit (get lead-artist exhibition-data) u15)
                    (ok {appreciated: true, appreciation-percentage: appreciation-percentage})
                )
                (ok {appreciated: false, appreciation-percentage: appreciation-percentage})
            )
        )
    )
)

(define-public (claim-creative-rewards)
    (let ((artist-data (unwrap! (map-get? community-artists tx-sender) err-not-active-artist))
          (blocks-since-creation (- stacks-block-height (get last-creation-block artist-data)))
          (creative-reward (/ (* (get creativity-tokens artist-data) (get artistic-merit artist-data) blocks-since-creation) u18000)))
        
        (asserts! (get is-active artist-data) err-not-active-artist)
        (asserts! (> creative-reward u0) err-invalid-token-count)
        
        (map-set community-artists tx-sender 
            (merge artist-data {last-creation-block: stacks-block-height}))
        
        (ok creative-reward)
    )
)

(define-public (adjust-consensus-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender gallery-curator) err-curator-only)
        (asserts! (and (>= new-threshold u1) (<= new-threshold u100)) err-invalid-token-count)
        (var-set community-consensus-threshold new-threshold)
        (ok new-threshold)
    )
)

;; Private functions
(define-private (elevate-artistic-merit (artist principal) (points uint))
    (match (map-get? community-artists artist)
        artist-data 
        (let ((current-merit (get artistic-merit artist-data))
              (elevated-merit (+ current-merit points))
              (final-merit (if (<= elevated-merit u100) elevated-merit u100)))
            (map-set community-artists artist 
                (merge artist-data {artistic-merit: final-merit}))
            
            ;; Also update the artistic-merit-scores map
            (let ((current-data (default-to {merit: u50, last-updated: u0, creative-contributions: u0} 
                                  (map-get? artistic-merit-scores artist))))
                (map-set artistic-merit-scores artist 
                    {
                        merit: final-merit,
                        last-updated: stacks-block-height,
                        creative-contributions: (+ (get creative-contributions current-data) u1)
                    }
                )
                true
            )
        )
        false ;; Return false if artist not found
    )
)

;; Contract initialization
(begin
    (map-set community-artists gallery-curator 
        {creativity-tokens: u0, artistic-merit: u100, last-creation-block: stacks-block-height, is-active: true})
    (map-set artistic-merit-scores gallery-curator 
        {merit: u100, last-updated: stacks-block-height, creative-contributions: u0})
)