;;; consult-ugrep.el --- Consult search command using ugrep -*- lexical-binding: t; -*-

;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1") (consult "3.0"))

;;; Commentary:
;; A `consult-ripgrep'-style command backed by ugrep. It uses
;; ugrep's grep-compatible output format so that Consult can parse
;; and preview the results.

;;; Code:

(declare-function consult--build-args "consult" (arg))
(declare-function consult--command-split "consult" (str))
(declare-function consult--compile-regexp "consult" (input type ignore-case))
(declare-function consult--grep "consult" (prompt make-builder dir initial))
(declare-function consult--grep-lookahead-p "consult" (&rest cmd))
(declare-function consult--highlight-literals "consult" (arg ignore-case))
(declare-function consult--join-regexps "consult" (regexps type))

(defcustom consult-ugrep-args
  '("ugrep"
    "--no-config"
    "--index"
    "--null"
    "--line-buffered"
    "--color=never"
    "--smart-case"
    "--no-heading"
    "--with-filename"
    "--line-number"
    "--ignore-binary"
    "--decompress"
    "--ignore-files"
    "-r")
  "Command line arguments for ugrep, see `consult-ugrep'.
The dynamically computed arguments are appended.
Can be either a string, or a list of strings or expressions."
  :type '(choice string (repeat (choice string sexp)))
  :group 'consult)

(defun consult-ugrep--make-builder (paths)
  "Create a ugrep command line builder for PATHS."
  (let* ((cmd (consult--build-args consult-ugrep-args))
         ;; ugrep's --index does not support -P (PCRE2); use POSIX ERE.
         (type (if (and (not (member "--index" cmd))
                        (consult--grep-lookahead-p (car cmd) "-P"))
                   'pcre
                 'extended)))
    (lambda (input)
      (pcase-let* ((`(,arg . ,opts) (consult--command-split input))
                   (flags (append cmd opts))
                   (ignore-case
                    (and (or (member "-i" flags)
                             (member "--ignore-case" flags)
                             (and (or (member "-j" flags)
                                      (member "--smart-case" flags))
                                  (let ((case-fold-search nil))
                                    (not (string-match-p "[[:upper:]]" arg))))))))
        (if (or (member "-F" flags)
                (member "--fixed-strings" flags))
            (cons (append cmd (list "-e" arg) opts paths)
                  (apply-partially #'consult--highlight-literals
                                   arg ignore-case))
          (pcase-let ((`(,re . ,hl)
                       (consult--compile-regexp arg type ignore-case)))
            (when re
              (cons (append cmd
                            (and (eq type 'pcre) '("-P"))
                            (list "-e" (consult--join-regexps re type))
                            opts paths)
                    hl))))))))

;;;###autoload
(defun consult-ugrep (&optional dir initial)
  "Search with `ugrep' for files in DIR with INITIAL input.
See `consult-grep' for details."
  (interactive "P")
  (require 'consult)
  (consult--grep "Ugrep" #'consult-ugrep--make-builder dir initial))

(provide 'consult-ugrep)
;;; consult-ugrep.el ends here
