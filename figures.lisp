;;; Generate build/version.tex and build/out.tex, the files LaTeX needs.
;;; Unlike fare-phd/build, this needs neither inferior-shell nor the
;;; picture conversion used for HTML, only the diagram backend.
(uiop:define-package :fare-phd/figures
  (:use :common-lisp :uiop :fare-phd/diagram-db :fare-phd/pstricks-diagrams)
  (:export #:main))
(in-package :fare-phd/figures)

(defun phd-dir ()
  (asdf:system-relative-pathname :fare-phd ""))

(defun git-output (&rest arguments)
  (run-program (cons "git" arguments)
               :directory (phd-dir) :output '(:string :stripped t)))

(defun version-latex ()
  (format nil "\\newcommand{\\gitDescription}{~A}~%\\newcommand{\\gitTimestamp}{~A}~%"
          (git-output "describe" "--tags" "--always")
          (git-output "log" "-1" "--format=format:%cI")))

(defun write-file-if-different (pathname contents)
  (ensure-directories-exist pathname)
  (unless (and (probe-file pathname) (equal contents (read-file-string pathname)))
    (with-output-file (s pathname :if-exists :supersede)
      (write-string contents s))))

(defun main (&rest ignored)
  (declare (ignore ignored))
  (with-current-directory ((phd-dir))
    (write-file-if-different (subpathname (phd-dir) "build/version.tex")
                             (version-latex))
    (create-out.tex))
  t)
