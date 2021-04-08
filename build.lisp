;;; Experimental work towards building diagram files separately...
;;; (Non-working code just copied over from mkfig)
(defpackage :fare-phd/build
  (:use :common-lisp :uiop :fare-utils :inferior-shell
	:fare-phd/diagram-db :fare-phd/pstricks-diagrams :fare-phd/picture-conversion))
(in-package :fare-phd/build)

(defun phd-dir ()
  (asdf:system-relative-pathname :fare-phd ""))

(defun git-description (&key directory)
  (run-program '("git" "describe" "--tags") :directory directory :output '(:string :stripped t)))
(defun git-timestamp (&key directory)
  (run-program '("git" "log" "-1" "--format=format:%cI") :directory directory :output '(:string :stripped t)))
(defun git-information-in-latex ()
  (format nil "\\newcommand{\\gitDescription}{~A}~%\\newcommand{\\gitTimestamp}{~A}~%"
          (git-description :directory (phd-dir)) (git-timestamp :directory (phd-dir))))
(defun ensure-version-in-latex ()
  (clobber-file-if-different
   (subpathname (phd-dir) "build/version.tex")
   (git-information-in-latex)))

(defun main (&rest ignored)
  (declare (ignore ignored))
  (ensure-version-in-latex)
  (create-out.tex)
  (process-all-figures)
  t)

#|
(defparameter *lock-file* "figures.lock"
  "This file gets updated with changes from ")

(defparameter *old-figures* (make-hash-table :test 'equal))

(defun get-process-id ()
  #+(and clisp unix syscalls) (glibc:getpid)
  #+sbcl (sb-posix:getpid)
  #-(or (and clisp unix syscalls)) (NIY))

(defun do-rename-file (old-pn new-pn)
  #+(and clisp unix syscalls)
  (posix:copy-file old-pn new-pn :method :rename :if-exists :overwrite)
  #-(or (and clisp unix syscalls))
  (progn
    (ignore-errors (delete-file new-pn))
    (rename-file old-pn new-pn)))

(defun do-lock-stream (s)
  #+(and clisp unix syscalls) (posix:stream-lock s t :block t :shared nil)
  #+sbcl (NIY s) ;; use sb-posix:flock when implemented
  #-(or (and clisp unix syscalls) sbcl) (NIY))

(defun do-unlock-stream (s)
  #+(and clisp unix syscalls) (posix:stream-lock s nil :block t :shared nil)
  #-(or (and clisp unix syscalls)) (NIY s))

(defun grab-lock-file (lock-pn)
  (unless
      (ignore-errors
       (with-open-file (s lock-pn
                          :direction :output
                          :if-exists :error
                          :if-does-not-exist :create)
         (write (get-process-id) :stream s)))
    (error "Couldn't grab lock file ~S" lock-pn)))

(defun release-lock-file (lock-pn)
  (delete-file lock-pn))

(defun call-with-grabbed-lock-file (lock-pn func)
  (grab-lock-file lock-pn)
  (unwind-protect
      (funcall func)
    (release-lock-file lock-pn)))

(defmacro with-grabbed-lock-file (lock-pn &body body)
  `(call-with-grabbed-lock-file ,lock-pn #'(lambda () ,@body)))

(defun cleanup-atomically-replaced-file (main-pn new-pn check)
  (if-bind (x) (funcall check new-pn)
     (progn
       (do-rename-file new-pn main-pn)
       (values x t))
   (if-bind (x) (funcall check main-pn)
      (values x nil)
    (progn
      (delete-file main-pn)
      (values nil nil)))))

(defun atomically-replacing-file (lock-pn main-pn new-pn check action
                                         &key element-type external-format)
  (with-grabbed-lock-file lock-pn
     (let ((old-value (cleanup-atomically-replaced-file main-pn new-pn check)))
       (with-open-file (s new-pn
                         :direction :output
                         :element-type element-type
                         :external-format external-format
                         :if-exists :error
                         :if-does-not-exist :create)
          (funcall action s old-value))
       (multiple-value-bind (new-value successp)
          (cleanup-atomically-replaced-file main-pn new-pn check)
        (unless successp
          (error "Didn't produce proper content for ~S" main-pn))
        new-value))))

(defun check-figures-file (pn)
  (ignore-errors
    (with-open-file (s pn
                      :direction :input
                      :if-does-not-exist :error)
      (let* ((*read-eval* nil)
            (contents (read s)))
       (unless (and (listp contents)
                    (eq (car contents) 'figures))
         (error "Invalid figures file."))
       contents))))

(defun do-make-all-figure-files (log old-control-contents)
  (intern-old-control-contents old-control-contents)
  (update-required-figure-files)
  (write (make-control-contents) :stream log))

(defun make-all-figure-files ()
  (NIY 'atomically-replacing-file
   *lock-file* ;; *control-file* *temporary-control-file*
   'check-figures-file 'do-make-all-figure-files))

(defun intern-old-control-contents (old-control-contents)
  ;(NIY)
  old-control-contents
  (values))

(defun update-required-figure-files ()
  (cleanup-old-figures)
  (generate-new-figures))

'(defun old-figure-valid-p (figure)
  figure ;(NIY)
  t)

'(defun cleanup-old-figures ()
  ;(NIY)
  (maphash #'(lambda (key val)
              (unless (old-figure-valid-p val)
                (remhash key *old-figures*)))
          *old-figures*)
  (values))

'(defun generate-new-figures ()
  ;(NIY)
  (values))

'(defun make-control-contents ()
  ;(NIY)
  (values))

;(defparameter figures)
;;; Continue here...
;;; use ps2eps, epstopdf and ImageMagick's convert (calling gs) for eps=>png

(defun file-exists-readably-p (path)
  (ignore-errors
    (with-open-file (s path :direction :input :if-does-not-exist :error)
      t)))

(defun file-contents (path)
  (ignore-errors
    (with-open-file (s path :direction :input :if-does-not-exist :error)
      '(let
      ))))
|#
