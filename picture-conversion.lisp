;;; Experimental work towards building diagram files separately...
;;; (Non-working code just copied over from mkfig)
(uiop:define-package :fare-phd/picture-conversion
  (:use :common-lisp :uiop :trivia :trivia.ppcre :parse-number
   :inferior-shell)
  (:export #:process-all-figures))
(in-package :fare-phd/picture-conversion)

(defun build-dir () (asdf:system-relative-pathname "fare-phd" "build/"))

(defun line-bounding-box (line)
  (match line
    ((ppcre "^%%(HiRes)?BoundingBox: (\\d+(?:[.]\\d+)?) (\\d+(?:[.]\\d+)?) (\\d+(?:[.]\\d+)?) (\\d+(?:[.]\\d+)?)$" hires x0 y0 x1 y1)
     (cons (and hires t) (mapcar 'parse-number (list x0 y0 x1 y1))))))

(defun file-bounding-box (file)
  (with-input (file)
    (loop :for line = (read-line file nil nil) :while line
      :thereis (line-bounding-box line))))

(defun fix-bounding-box (in out)
  (with-input-file (in in :external-format :latin1)
    (with-output-file (out out :external-format :latin1)
      (loop :for line = (read-line in nil nil)
        :for bbox = (and line (line-bounding-box line))
        :for (hi x0 y0 x1 y1) = bbox
        :while line :do
        (if bbox
            (format out "%%~@[HiRes~*~]BoundingBox: ~D ~D ~D ~D~%"
                    hi (1- x0) (1- y0) (1+ x1) (1+ y1))
            (println line out))))))

(defun all-figures-tex ()
  (directory-files (build-dir) "fig-*.tex"))

(defun process-all-figures ()
  (map () 'process-figure (all-figures-tex)))

(defun process-figure (fig)
  (nest
   (labels ((f (type) (make-pathname :name (pathname-name fig) :type type)))
     (format t ";; Processing ~A~%" (f nil)))
   (with-current-directory ((build-dir)))
   (unless (if-let ((png (file-exists-p (f "png"))))
             (<= (safe-file-write-date fig) (safe-file-write-date png)))
     (run/i `(latex ,(f "tex") (<& -)) :show t)
     (run/i `(dvips ,(f "dvi")) :show t)
     (delete-file-if-exists (f "eps"))
     (run/i `(ps2eps ,(f "ps")) :show t)
     (delete-file-if-exists (f "fixbb.eps"))
     ;; gs -q -dNOPAUSE -dBATCH -dALLOWPSTRANSPARENCY -sDEVICE=bbox foo.ps 2>&1
     (fix-bounding-box (f "eps") (f "fixbb.eps"))
     (run/i `(epstopdf ,(f "fixbb.eps") ,(f "pdf")) :show t))
   (destructuring-bind (x0 y0 x1 y1) (cdr (file-bounding-box (f "fixbb.eps"))))
   (let ((geometry (format nil "~Dx~D"
                           (* 8 (+ 1 (- x1 x0)))
                           (* 8 (+ 1 (- y1 y0)))))))
   (run/i `(convert "-density" "600x600" "-antialias"
                    "-background" "white" "-flatten" ;; don't make it transparent
                    ,(f "eps") "-geometry" ,geometry ,(f "png"))
          :show t)))

(defun main (&rest ignored)
  (declare (ignore ignored))
  (process-all-figures)
  t)
