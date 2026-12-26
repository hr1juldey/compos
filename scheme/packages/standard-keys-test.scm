;;; standard-keys-test.scm --- the preset a first run gets: the chords answer
;;; from boot, the toggle hands them to Emacs and back, the hints print the
;;; preset's chord, and the welcome page names it.

(domain! 'commands)
(effects! '(read))

(deftest 'standard-keys-answer-from-boot
  "the preset's chords answer ahead of the global map"
  (lambda ()
    (check-equal! (key-binding "C-s") "save-buffer" "C-s saves")
    (check-equal! (key-binding "C-z") "undo" "C-z undoes")
    (check-equal! (key-binding "C-f") "isearch-forward" "C-f finds")
    (check-equal! (key-binding "C-o") "find-file" "C-o opens")
    (check-equal! (key-binding "C-k") "command-palette" "C-k commands")))

(deftest 'standard-keys-toggle-gives-emacs-back
  "the toggle hands the chords to Emacs and takes them back"
  (lambda ()
    (run-command "standard-keys-mode")
    (check-equal! (key-binding "C-s") "isearch-forward" "Emacs's C-s answers")
    (check-equal! (key-binding "C-k") "kill-line" "Emacs's C-k answers")
    (run-command "standard-keys-mode")
    (check-equal! (key-binding "C-s") "save-buffer" "the preset answers again")))

(deftest 'standard-keys-hints-print-the-preset-chord
  "a hint whose command the preset binds prints the preset's key"
  (lambda ()
    (let* ((hints (echo-hints-of '(("s-p" "commands" "command-palette"))))
           (printed (car (car hints))))
      (check-equal! printed "⌃-k" "the hint prints the preset's C-k"))))

(deftest 'the-welcome-names-the-preset-chords
  "the welcome page names the chords the preset answers"
  (lambda ()
    (check-true! (pair? (re-match "Ctrl\\+O" (setup-welcome-document))) "the open chord is Ctrl+O")
    (check-true! (pair? (re-match "Ctrl\\+S" (setup-welcome-document))) "the save chord is Ctrl+S")))
