;;;;; Generating TikZ diagrams
;;;;
;;;; Figures are described in diagram-db.lisp with NODE and AR inside
;;;; REGISTER-FIGURES; CREATE-OUT.TEX writes them as TikZ, which pdfLaTeX
;;;; and LuaLaTeX render directly.
;;;;
;;;; Arrow features (letters of the :TYPE keyword):
;;;;   c  conclusion      dashed and in the conclusion color
;;;;   0  invisible       drawn in almost-white ink, still takes up space
;;;;   a  association     bar at the origin (maps-to)
;;;;   n  nondeterministic wavy line, which can follow a curve
;;;;   p  partial         harpoon head, the usual notation for partial maps
;;;;   r  relation        bar across the middle, for implementations; labels
;;;;                      trade sides, as these arrows are drawn downwards
;;;;   f  functor         filled triangular head
;;;;   i  injective       tail at the origin
;;;;   s  surjective      double head
;;;;   u  untipped        no head
;;;; Every distinction is carried by line style or arrow shape, not by
;;;; color alone, so figures stay readable in print and for the color blind.
;;;;
;;;; The TikZ styles live in the generated prefix (fig ... styles), so the
;;;; look can be adjusted in LaTeX without touching this file.

(uiop:define-package :fare-phd/tikz-diagrams
  (:use :common-lisp :uiop)
  (:export
   #:node #:ar
   #:register-figures #:create-out.tex))
(in-package :fare-phd/tikz-diagrams)

;;; ---------------------------------------------------------------------------
;;; Parameters

(defparameter *build-directory* "build/")

(defparameter =unit= "1.8cm" "Distance between two grid positions.")
(defparameter =conclusion-color-rgb= '(0 .5 1)
  "Blue: distinguishable for the color blind, unlike red.")
(defparameter =almost-white-rgb= '(.99 .99 .99))
(defparameter =tip-options= "scale=1.3"
  "arrows.meta options added to every arrow tip.")

;;; ---------------------------------------------------------------------------
;;; Small utilities

(defun fmt-num (x)
  "Print a number compactly: 2 not 2.000, 0.75 not 0.750."
  (let* ((s (format nil "~,3F" x))
         (s (if (find #\. s) (string-right-trim "0" s) s)))
    (string-right-trim "." s)))

(defun clobber-file-if-different (pathname contents)
  "Write CONTENTS to PATHNAME unless it already holds exactly that,
so unchanged figures keep their timestamps and are not rebuilt."
  (ensure-directories-exist pathname)
  (unless (and (probe-file pathname)
               (equal contents (read-file-string pathname)))
    (with-output-file (s pathname :if-exists :supersede)
      (write-string contents s)))
  pathname)

(defun LaTeX-name (x)
  "The LaTeX command name for a figure symbol:
SIMPLE-TOWER-10 becomes simpleTowerxX."
  (if (not (symbolp x))
      x
      (with-output-to-string (s)
        (loop with n = (symbol-name x)
              with l = (length n)
              with i = 0
              with upcase-next = nil
              while (< i l) do
                (let ((c (aref n i)))
                  (cond
                    ((alpha-char-p c)
                     (princ (if upcase-next (char-upcase c) (char-downcase c)) s)
                     (setf upcase-next nil)
                     (incf i))
                    ((digit-char-p c)
                     (multiple-value-bind (v j)
                         (parse-integer n :start i :junk-allowed t)
                       (format s "x~@R" v)
                       (setf upcase-next nil i j)))
                    (t (setf upcase-next t)
                       (incf i))))))))

(defun make-figure-pn (name)
  (strcat *build-directory* "fig-" (LaTeX-name name) ".tex"))

;;; ---------------------------------------------------------------------------
;;; Internal representation

(defstruct node tag type label x y)
(defstruct arrow type curvature style out in from to label catlabel)
(defstruct figure
  (name->node nil) (nodes nil) (arrows nil)
  (max-x nil) (max-y nil) (cur-x 0) (cur-y 0)
  (tag-count -1))

(defvar *figure* nil "The figure being built.")
(defvar *figures* nil "List of (name . figure), most recent first.")

(defun gentag ()
  "Node names of letters only, as TikZ is happiest with those."
  (let ((n (incf (figure-tag-count *figure*))))
    (with-output-to-string (s)
      (princ "N" s)
      (loop do (multiple-value-bind (q r) (floor n 26)
                 (princ (code-char (+ (char-code #\a) r)) s)
                 (setf n q))
            while (plusp n)))))

;;; ---------------------------------------------------------------------------
;;; Automatic placement: a node given only y goes right of the
;;; nodes already on that row; a node given only x goes below its column.

(defun maxc (x y) (cond ((null x) y) ((null y) x) (t (max x y))))

(defun next-x ()
  (with-slots (nodes cur-y cur-x) *figure*
    (let ((n nil))
      (dolist (node nodes)
        (when (<= (abs (- (node-y node) cur-y)) 0.5)
          (setf n (maxc n (1+ (node-x node))))))
      (setf cur-x (or n 0)))))

(defun next-y ()
  (with-slots (nodes cur-y cur-x) *figure*
    (let ((n nil))
      (dolist (node nodes)
        (when (<= (abs (- (node-x node) cur-x)) 0.5)
          (setf n (maxc n (1+ (node-y node))))))
      (setf cur-y (or n 0)))))

(defun next-x-y ()
  (with-slots (cur-x cur-y max-x) *figure*
    (setf cur-y 0)
    (let ((x (next-x)))
      (if (and max-x (>= x max-x))
          (progn (setf cur-x 0) (values 0 (next-y)))
          (values x cur-y)))))

(defun get-pos (x y)
  (with-slots (cur-x cur-y) *figure*
    (cond
      ((and x y) (setf cur-x x cur-y y) (values x y))
      (x (setf cur-x x) (values x (next-y)))
      (y (setf cur-y y) (values (next-x) y))
      (t (next-x-y)))))

;;; ---------------------------------------------------------------------------
;;; Diagram elements

(defun node (name &key (label name) type x y)
  (multiple-value-bind (x y) (get-pos x y)
    (let ((node (make-node :tag (gentag) :type type :label label :x x :y y)))
      (push node (figure-nodes *figure*))
      (push (cons name node) (figure-name->node *figure*))
      node)))

(defun name->node (name)
  (or (cdr (assoc name (figure-name->node *figure*) :test #'equal))
      (error "No node named ~S in this figure" name)))

(defun ar (&key type from to label catlabel (curvature 0) style out in)
  "An arrow. CURVATURE bends it left (positive) or right (negative), in
degrees; OUT and IN instead give the angles at which it leaves FROM and
enters TO. STYLE is a line style such as :DOTTED."
  (let ((arrow (make-arrow :type type :curvature curvature :style style
                           :out out :in in :label label
                           :catlabel catlabel
                           :from (name->node from) :to (name->node to))))
    (push arrow (figure-arrows *figure*))
    arrow))

(defun arrow-features (type)
  (coerce (string-downcase (if type (string type) "")) 'list))

;;; ---------------------------------------------------------------------------
;;; TikZ output

(defun tikz-coordinate (node)
  ;; Grid y grows downwards.
  (format nil "(~A,~A)" (fmt-num (node-x node)) (fmt-num (- (node-y node)))))

(defun label-text (x)
  (if (stringp x) x (princ-to-string x)))

(defun math (x)
  "X as math in a node, or nothing for an empty label."
  (let ((text (label-text x)))
    (if (equal text "") "" (strcat "$" text "$"))))

(defun tikz-node (node)
  (format nil "\\node[fig node~:[~;, fig conclusion node~]] (~A) at ~A {~A};~%"
          (eq (node-type node) :c)
          (node-tag node) (tikz-coordinate node) (math (node-label node))))

(defun arrow-tips (features)
  "The arrows.meta tip specification for an arrow's features."
  (let* ((head (if (member #\f features) "Latex" "To"))
         (head (strcat head "[" =tip-options=
                       (if (member #\p features) ", harpoon" "") "]"))
         (heads (cond ((member #\u features) "")
                      ((member #\s features) (strcat head " " head))
                      (t head)))
         (tail (cond ((member #\a features) (strcat "Bar[" =tip-options= "]"))
                     ((member #\i features)
                      (strcat "To[reversed, " =tip-options= "]"))
                     (t ""))))
    (format nil "{~A}-{~A}" tail heads)))

(defun tikz-arrow (ar)
  (with-slots (type curvature style out in from to label catlabel) ar
    (let* ((features (arrow-features type))
           (options
             (remove nil
                     (append
                      (list "fig arrow" (arrow-tips features))
                      (list (and (member #\c features) "fig conclusion")
                            (and (member #\0 features) "fig invisible")
                            (and (member #\n features) "fig nondet")
                            (and (member #\p features) "fig partial")
                            (and (member #\r features) "fig relation"))
                      (unless (zerop curvature)
                        (list (if (plusp curvature)
                                  (strcat "bend left=" (fmt-num curvature))
                                  (strcat "bend right=" (fmt-num (- curvature))))))
                      (when style (list (string-downcase style)))
                      (when out (list (format nil "out=~A" out)))
                      (when in (list (format nil "in=~A" in)))))))
      (with-output-to-string (s)
        (format s "\\draw[~{~A~^, ~}] (~A) to" options (node-tag from))
        (when label
          (format s " node[fig label~:[~;, swap~]] {~A}"
                  (member #\r features) (math label)))
        (when catlabel
          (format s " node[fig ~:[~;relation ~]catlabel] {~A}"
                  (member #\r features) (math catlabel)))
        (format s " (~A);~%" (node-tag to))))))

(defun tikz-figure (figure)
  "The tikzpicture for a figure."
  (with-output-to-string (s)
    (format s "\\begin{tikzpicture}[fig picture]~%")
    (dolist (node (reverse (figure-nodes figure)))
      (write-string (tikz-node node) s))
    (dolist (ar (reverse (figure-arrows figure)))
      (write-string (tikz-arrow ar) s))
    (format s "\\end{tikzpicture}")))

;;; ---------------------------------------------------------------------------
;;; Shared LaTeX definitions

(defun rgb (list) (format nil "~{~A~^,~}" (mapcar #'fmt-num list)))

(defun prefix ()
  "Definitions needed by the figures. Load tikz with the libraries
arrows.meta, decorations.pathmorphing, decorations.markings and bending before this."
  (strcat
   "%BEGIN IMAGE
\\definecolor{conclusioncolor}{rgb}{" (rgb =conclusion-color-rgb=) "}
\\definecolor{almostwhitecolor}{rgb}{" (rgb =almost-white-rgb=) "}
\\providecommand\\theconclusioncolor{\\color{conclusioncolor}}
\\providecommand\\thealmostwhitecolor{\\color{almostwhitecolor}}
\\providecommand\\black{\\color{black}}
\\providecommand\\Pt[1]{{\\small\\texttt{#1}}}
\\chardef\\mybackslash=\"5C
\\tikzset{
  fig picture/.style={x=" =unit= ", y=" =unit= ",
    baseline=(current bounding box.center)},
  fig node/.style={anchor=base, inner sep=2.5pt, outer sep=1.5pt},
  fig conclusion node/.style={text=conclusioncolor},
  fig arrow/.style={line width=0.4pt, shorten <=1.5pt, shorten >=2pt},
  fig conclusion/.style={dashed, color=conclusioncolor},
  fig invisible/.style={color=almostwhitecolor},
  fig partial/.style={},
  fig relation/.style={postaction={decorate, decoration={markings,
    mark=at position 0.5 with {\\draw[solid, -, shorten <=0pt, shorten >=0pt]
      (0,-3pt) -- (0,3pt);}}}},
  fig nondet/.style={solid, decorate, decoration={snake, amplitude=0.5mm,
    segment length=1.6mm, pre length=0.5mm, post length=1.5mm}},
  fig label/.style={auto, inner sep=3.5pt, font=\\scriptsize},
  fig catlabel/.style={auto, swap, inner sep=3.5pt, font=\\scriptsize,
    text=black},
  fig relation catlabel/.style={auto, inner sep=3.5pt, font=\\scriptsize,
    text=black},
}
%END IMAGE

"))

(defparameter *standalone-preamble*
  "\\documentclass[border=2pt]{standalone}
\\usepackage{amsmath,amstext,amssymb}
\\usepackage{tikz}
\\usetikzlibrary{arrows.meta,decorations.pathmorphing,decorations.markings,bending}
")

;;; ---------------------------------------------------------------------------
;;; Registering figures and producing the files

(defmacro register-figures (&rest figures)
  `(progn ,@(mapcar (lambda (x) `(register-figure ,@x)) figures)))

(defmacro register-figure (name &body body)
  `(do-register-figure ',name (lambda () ,@body)))

(defun do-register-figure (name thunk)
  (let ((*figure* (make-figure)))
    (funcall thunk)
    (let ((nodes (figure-nodes *figure*)))
      (setf (figure-max-x *figure*) (reduce #'max nodes :key #'node-x)
            (figure-max-y *figure*) (reduce #'max nodes :key #'node-y)))
    (setf *figures* (cons (cons name *figure*)
                          (remove name *figures* :key #'car)))))

(defun make-figure-file (name body)
  "A standalone document for one figure, which pdflatex crops to the figure."
  (clobber-file-if-different
   (make-figure-pn name)
   (strcat *standalone-preamble* (prefix)
           "\\begin{document}
" body "
\\end{document}
")))

(defun figure-definitions ()
  (with-output-to-string (s)
    (dolist (fig (reverse *figures*))
      (let ((body (tikz-figure (cdr fig))))
        (format s "\\newcommand{\\~A}{%~%~A}~%~%" (LaTeX-name (car fig)) body)
        (make-figure-file (car fig) body)))
    (format s "\\newcommand{\\testallfigures}{%~%")
    (dolist (fig (reverse *figures*))
      (format s "\\indent Figure {\\tt ~(~A~)} --- {\\tt\\mybackslash ~A}: \\\\*[1em]%~%~
                 \\hskip 5em {} \\(\\~A\\)\\\\[3em]~%"
              (car fig) (LaTeX-name (car fig)) (LaTeX-name (car fig))))
    (format s "}~%")))

(defun create-out.tex ()
  "Write build/out.tex with the shared definitions and one command per
figure, and build/fig-NAME.tex for each figure."
  (clobber-file-if-different
   (strcat *build-directory* "out.tex")
   (strcat (prefix) (figure-definitions)))
  t)
