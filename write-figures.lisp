;;; And now for the figures themselves
(defpackage :fare-phd/write-figures
  (:use :common-lisp :uiop :fare-phd/pstricks-diagrams :fare-phd/diagram-db))
(in-package :fare-phd/write-figures)

;;; When all is said, do the job
(defun main (&rest ignored)
  (declare (ignore ignored))
  (write-stuff)
  t)
