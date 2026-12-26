;;; standard-keys --- the preset a first run gets. The chords people already
;;; know answer first: C-s saves, C-z undoes, C-f finds, C-o opens, C-k opens
;;; the command palette. The map answers ahead of the global map, so every
;;; Emacs chord survives; M-x standard-keys-mode gives them back, and the
;;; echo hints print the chord the preset answers with.

(require 'appearance) ; echo-hints-of and the keycap printer publish the hints

(domain! 'commands)
(effects! '(read))

(define-keymap! "standard-keys-map")

(defvar '*standard-keys-bindings*
  '(("C-s" "save-buffer")
    ("C-z" "undo")
    ("C-f" "isearch-forward")
    ("C-o" "find-file")
    ("C-k" "command-palette")))

(defvar '*standard-keys-on* #f)

(defvar '*echo-hints-translate* #f)

(define (standard-keys--preset-key command)
  ;; the preset's chord for COMMAND, or #f when the preset does not bind it
  (let loop ((bs *standard-keys-bindings*))
    (cond ((null? bs) #f)
          ((equal? (cadr (car bs)) command) (car (car bs)))
          (else (loop (cdr bs))))))

(define (standard-keys--install!)
  (for-each
   (lambda (p) (define-key "standard-keys-map" (car p) (cadr p)))
   *standard-keys-bindings*)
  (global-minor-maps!
   (cons "standard-keys-map"
         (remove (lambda (m) (equal? m "standard-keys-map")) (global-minor-maps))))
  (set! *standard-keys-on* #t)
  ;; the hints reprint with the preset's chords
  (frame-chrome-set! "echo-hints" (echo-hints-of echo-key-hints)))

(define (standard-keys--remove!)
  (global-minor-maps!
   (remove (lambda (m) (equal? m "standard-keys-map")) (global-minor-maps)))
  (set! *standard-keys-on* #f)
  (frame-chrome-set! "echo-hints" (echo-hints-of echo-key-hints)))

;; the hints of other packages carry the command they run: a hint whose
;; command the preset binds prints the preset's chord
(set! *echo-hints-translate* standard-keys--preset-key)

(define-command "standard-keys-mode"
  "Toggle the standard preset: C-s saves, C-z undoes, C-f finds, C-o opens, C-k opens the command palette. Again gives Emacs's chords back"
  (lambda ()
    (if *standard-keys-on* (standard-keys--remove!) (standard-keys--install!))
    (message (string-append "Standard keys " (if *standard-keys-on* "on" "off")))))

(domain! 'ui)
(effects! '(read write))

(defcustom 'standard-keys #t
  "The standard preset answers from boot: C-s saves, C-z undoes, C-f finds, C-o opens, C-k opens the command palette. Emacs's chords stay, one toggle away with M-x standard-keys-mode."
  'group 'keymap
  'set (lambda (v) (if v (standard-keys--install!) (standard-keys--remove!))))

(effects! '(read))
(when standard-keys (standard-keys--install!))
