;;;;; Generating PSTricks diagrams

(uiop:define-package :fare-phd/pstricks-diagrams
  (:use :common-lisp)
  (:mix :fare-utils :uiop :alexandria)
  (:shadow #:make-node)
  (:export
   #:node #:ar
   #:register-figures #:main))
(in-package :fare-phd/pstricks-diagrams)

#|
TODO:
* put hypotheses in bold with larger arrows,
 while conclusion is in color.
 only do this if there was any :type :*c* in the current diagram
* Guess a bounding box by approximate abstract interpretation,
 and put everything into a psframebox of the right size;
 use a light gray background fillcolor and/or a grid for debugging.
* The functorial arrows are not easy enough to distinguish from the other ones.
* Suggestion: use PLT Racket's metapict instead?
  http://soegaard.github.io/docs/metapict/metapict.html

" |#

; -----------------------------------------------------------------------------
;;; Optimization
(declaim (optimize (speed 1) (safety 3) (debug 3)))
#+clisp (setq custom:*warn-on-floating-point-contagion* nil)

; -----------------------------------------------------------------------------
;;; External parameters

(defun make-figure-pn (x)
  (format nil "build/fig-~A.tex" (LaTeX-name x)))

(defparameter *figure-infrastructure-version* 1
  "Increase this version so as to force rebuild of all figures
when the infrastructure is upgraded in ways that lead to different rendering.")
(defparameter *control-file* "figures.out"
  "This file contains the status of  ")
(defparameter *temporary-control-file* "figures.tmp"
  "This file gets updated with changes from ")

; -----------------------------------------------------------------------------
;;; Internal stuff

(defparameter ueol #\newline
 "unsafe end-of-line for LaTeX")
(defparameter seol #(#\% #\newline)
 "safe end-of-line for LaTeX")
(defparameter feol "\\\\ " "forced end-of-line for LaTeX")

(defparameter =label-style= "\\black\\scriptstyle ")
(defparameter =colorname= "conclusioncolor")
(defparameter =color= `#(the ,=colorname=))
(defun colorparams (colorname)
  `((linecolor . ,colorname) (fillcolor . ,colorname)))
(defparameter =color-rgb=
  ;; '(.5 .9 1) ;; turquoise: too light
  ;; '(1 .4 .2)) ;; red: bad for the color blind
  '(0 .5 1)) ;; blue: good for the color blind
(defparameter =bold= "\\mathbf")
(defparameter =almost-white-name= "almostwhitecolor")
(defparameter =almost-white-rgb= '(.99 .99 .99))
(defparameter =almost-white= `#(the ,=almost-white-name=))

(defparameter =unit-val= 1.33d0)
(defparameter =unit-unit= "cm")
(defparameter =unit= `#(,=unit-val= ,=unit-unit=))
(defun units (x) `#(,(* x =unit-val=) ,=unit-unit=))

;; Figures
(defparameter *figures* nil
  "list of figures `(,name.,figure)")

;; Global output
(defparameter *out* t
  "output stream for the program")

; -----------------------------------------------------------------------------
;;; LaTeX output functions
(defun output-LaTeX-name (x s)
  "output a LaTeX name for a symbol"
  (princ #\\ s)
  (do-output-LaTeX-name x s))
(defun do-output-LaTeX-name (x s)
  "do output a LaTeX name for a symbol"
  (loop
    with n = (symbol-name x)
    with l = (length n)
    with i = 0
    with upcase-next = nil
    while (< i l) do
    (let ((c (aref n i)))
      (cond
       ((alpha-char-p c)
	(princ (funcall (if upcase-next #'char-upcase #'char-downcase) c) s)
	(setf upcase-next nil)
	(incf i))
       ((digit-char-p c)
	(multiple-value-bind (x j)
	    (parse-integer n :start i :junk-allowed t)
	  (princ (format nil "x~@R" x) s)
	  (setf upcase-next nil)
	  (setf i j)))
       (t (setf upcase-next t)
	  (incf i))))))
(defun LaTeX-name (x)
  "do output a LaTeX name for a symbol"
  (if (symbolp x)
      (let ((s (make-string-output-stream)))
	(do-output-LaTeX-name x s)
	(get-output-stream-string s))
    x))
(defun LaTeX-output-name (x)
  "do output a LaTeX name for a symbol"
;  `("verb|",x"|")
  `("\\tt\\mybackslash ",(LaTeX-name x)))

(defun LaTeX-out (x)
  "output a LaTeX construct"
;  #-XXX (write x :stream *out*) #+XXX
  (etypecase x
   (list
    (if (eq (car x) 'env)
	(let ((envtype (LaTeX-name (cadr x))))
	  (LaTeX-out-many `(begin(,envtype),@(cddr x)end(,envtype),ueol)))
      (LaTeX-out-many `(#\{ ,@x #\}))))
   (vector
    (LaTeX-out-many (coerce x 'list)))
   (symbol
    (output-LaTeX-name x *out*))
   (number
    (princ (format nil "~F" x) *out*))
   ((or string character)
    (princ x *out*))))

(defun LaTeX-out-many (x)
  "output a list of LaTeX constructs"
  (mapcar #'LaTeX-out x))

(defun LaTeX-newcommand (name body)
  "LaTeX construct to make a new command"
  `(newcommand (,name) #\% #\newline ,body ,ueol))

(defun LaTeX-invoke (fig)
  "LaTeX construct to invoke a figure"
  (let ((name (car fig)))
    name))

; -----------------------------------------------------------------------------
;;; Internal representation of diagrams, with global working values

(eval-when (:compile-toplevel :load-toplevel :execute)

(defun spec->name (spec)
  "extract the name of a defstruct specification"
  (cond ((symbolp spec) spec)
	((and (listp spec) (<= 1 (length spec))) (first spec))
	(t (error "bad specification"))))
(defun spec->init (spec)
  "extract the init part of a defstruct specification"
  (cond ((and (listp spec) (<= 2 (length spec))) (second spec))
	((or (symbolp spec) (listp spec)) nil)
	(t (error "bad specification"))))
)
(defmacro defmystruct (struct &rest fields)
  "define a structure meant to save and restore a set of global parameters"
  (let ((name (spec->name struct))
	(field-names (mapcar #'spec->name fields))
	(field-inits (mapcar #'spec->init fields)))
    `(progn
       (defstruct ,struct ,@fields)
       ,@(mapcar #'(lambda (field init)
		    `(defvar ,(conc-symbol :* field :*) ,init))
		field-names field-inits)
       (defun ,(conc-symbol :save- name) ()
	 (,(conc-symbol :make- name)
	  ,@(mapcan #'(lambda (field)
			(list (conc-keyword field)
			      (conc-symbol :* field :*)))
		    field-names)))
       (defun ,(conc-symbol :save- name :-into) (,name)
	 (setf
	  ,@(mapcan #'(lambda (field)
			(list `(,(conc-symbol name :- field) ,name)
			      (conc-symbol :* field :*)))
		    field-names))
	 ,name)
       (defun ,(conc-symbol :restore- name) (,name)
	 (setf
	  ,@(mapcan #'(lambda (field)
			(list (conc-symbol :* field :*)
			      `(,(conc-symbol name :- field) ,name)))
		    field-names))
	 (values)))))

(defvar *tag-count* -1)
(defun my-digit-char (n) (aref "abcdefghijklmnopqrstuvwxyz" n))
(defun make-tag (n)
  "like define valid LaTeX/PSTricks tags with only letters."
  (do* ((len (+ 4 (floor (log (1+ n) 26))))
	(str (make-string len :initial-element #\G))
	(x (1- len) (1- x))
	(r (setf (aref str 0) #\T (aref str 1) #\a)))
      ((= x 2) str)
    (multiple-value-setq (n r) (floor n 26))
    (setf (aref str x) (my-digit-char r))))
(defun gentag () (make-tag (incf *tag-count*)))

(defstruct node
  tag
  type
  label
  x
  y)
(defstruct arrow
  type
  curve
  curvature
  parameters
  from
  to
  label ; up
  catlabel) ; down
(defmystruct figure
  name->node
  nodes
  arrows
  has-conclusion
  max-x
  max-y
  cur-x
  cur-y)

(defun call-with-figure (figure thunk &key save-back)
  (let ((old-figure (save-figure))
	(new-figure figure)
	(thunk thunk))
     (restore-figure new-figure)
     (prog1 (funcall thunk)
       (if save-back (save-figure-into new-figure))
       (restore-figure old-figure))))
(defmacro with-figure (figure &body body)
  `(call-with-figure ,figure (lambda () ,@body) :save-back t))
(defmacro using-figure (figure &body body)
  `(call-with-figure ,figure (lambda () ,@body)))

(defun make-new-figure (thunk)
  (let ((figure (make-figure)))
    (with-figure figure
      (funcall thunk)
      (normalize-figure)
      figure)))
(defmacro new-figure (&body body)
  `(make-new-figure (lambda () ,@body)))

; -----------------------------------------------------------------------------
;;; Coordinates in a diagram

(defun maxc/2 (x y)
  "maximum of two numbers with nil for -infinity and t for +infinity"
  (cond
    ((null x) y)
    ((null y) x)
    ((or (eq x t) (eq y t)) t)
    (t (max x y))))
(defun maxc/list (list) (reduce #'maxc/2 list :initial-value nil))
(defun maxc (&rest args) (maxc/list args))

(defun set-x (x) (setf *cur-x* x))
(defun set-y (y) (setf *cur-y* y))

(defun next-x ()
  (loop with n = nil for node in *nodes*
    when (<= (abs (- (node-y node) *cur-y*)) 0.5)
    do (setf n (maxc n (1+ (node-x node))))
    finally (let ((x (or n 0))) (set-x x) (return x))))
(defun next-y ()
  (loop with n = nil for node in *nodes*
    when (<= (abs (- (node-x node) *cur-x*)) 0.5)
    do (setf n (maxc n (1+ (node-y node))))
    finally (let ((y (or n 0))) (set-y y) (return y))))
(defun next-x-y ()
  (set-y 0)
  (let ((x (next-x)) (y *cur-y*))
    (if (and *max-x* (>= x *max-x*))
	(progn (set-x 0) (values 0 (next-y)))
      (progn (set-x x) (values x y)))))

(defun get-pos (x y)
  (cond
   ((and x y) (set-x x) (set-y y) (values x y))
   (x (set-x x) (values x (next-y)))
   (y (set-y y) (values (next-x) y))
   (t (next-x-y))))

; -----------------------------------------------------------------------------
;;; PSTricks parameters

(defun parameter-name (p)
  (etypecase p
    (string p)
    (symbol (string-downcase (symbol-name p)))))
(defun make-parameters (parm)
  (cdr (loop for x in parm append
             (list "," (parameter-name (car x)) "=" (cdr x)))))
(defun make-parameter-options (parm)
  (if parm `("[",@(make-parameters parm)"]")))

; -----------------------------------------------------------------------------
;;; Diagram element: sub-figures

;(defun grid (width height &rest elements) ; NIY
;  (NIY))

;(defun line (&rest elements)
;  (apply #'grid nil 1 elements))

; -----------------------------------------------------------------------------
;;; Diagram element: node

(defun node (name &key (label name) type x y)
  (multiple-value-bind (x y) (get-pos x y)
    (let* ((tag (gentag))
	   (node (make-node :tag tag :type type :label label :x x :y y)))
      #|(setf (symbol-value tag) node)|#
      (if (eq type :c) (setf *has-conclusion* t))
      (push node *nodes*)
      (push (cons name node) *name->node*)
      node)))

(defun name->node (name)
  (association name *name->node* :if-not-found :error))

(defun node-position (node)
  (cons (node-x node) (node-y node)))

; -----------------------------------------------------------------------------
;;; Diagram element: arrow

;; special arrow features, and their visual effect
(defconstant ar-conclusion #\c) ; color (h hypothesis black)
(defconstant ar-invisible #\0) ; invisible ink
(defconstant ar-association #\a) ; | at origin (t type nothing at origin)
(defconstant ar-nondet #\n) ; curved line (d deterministic straight line) !
(defconstant ar-partial #\p) ; dashed line (1 total full line)
(defconstant ar-functor #\f) ; full tip (x unknown > tip)
(defconstant ar-injective #\i) ; u at origin (m many-to-one, nothing) !
(defconstant ar-surjective #\s) ; double tip (u unreachable values)
;(defconstant ar-left #\l) ; curved to the left -- used :curvature instead
(defconstant ar-untipped #\u) ; no tip (u unreachable values)

(defparameter arrow-types "canpfis"
  "c conclusion, h hypothesis, - neither
   a association, t type
   n non-deterministic, d deterministic
   p partial, t total
   f functor, x unknown
   i injective, m many-to-one
   s surjective, u unreachable values")

(defun ar (&key type from to label catlabel (curvature 0) curve parameters)
  (let* ((fromnode (name->node from))
	 (tonode (name->node to))
	 (arrow (make-arrow :type type :curve curve
			    :curvature curvature :parameters parameters
			    :label label :catlabel catlabel
			    :from fromnode :to tonode)))
      (if (member ar-conclusion (arrow-type->features type))
	  (setf *has-conclusion* t))
      (push arrow *arrows*)
      arrow))

(defun from-node-position (arrow)
  (node-position (arrow-from arrow)))

; -----------------------------------------------------------------------------
;;; Doing things in order

(defun num-compare (a b)
  (cond
   ((< a b) '<)
   ((> a b) '>)
   (t '=)))

(defun plo-compare (a b)
  (let ((hi (num-compare (cdr a) (cdr b))))
    (if (eq hi '=)
	(num-compare (car a) (car b))
      hi)))

(defun plo-lessp (a b)
  (eq (plo-compare a b) '<))

(defun normalize-figure ()
  (setf *nodes* (sort *nodes* #'plo-lessp :key #'node-position)
	*arrows* (sort *arrows* #'plo-lessp :key #'from-node-position)
	*max-x* (extremum (mapcar #'node-x *nodes*) #'>)
	*max-y* (extremum (mapcar #'node-y *nodes*) #'>))
  (values))

; -----------------------------------------------------------------------------
;;; Transforming the internal representation of a figure into LaTeX

(defun LaTeX-make-node (node)
  (let ((attribute
	 (if (eq (node-type node) :c) `(,=color= #\space)))) ; conclusion?
	;; else (if *has-conclusion* =bold=) ...
  `(rput"[B](",(node-x node)",",(- (node-y node))")"
    (_Rnode(,(node-tag node))(,@attribute,(node-label node)))
    ,seol)))

(defun arrow-type->features (type)
  (coerce (string-downcase (conc-string (or type ""))) 'list))

(defun LaTeX-make-arrow (ar)
  (with-slots (type curvature parameters from to label catlabel curve) ar
    (let* ((features (arrow-type->features type))
	   (fromtip "")
	   (totip ">")
	   (curve (or curve 'ncline))
	   (label-style (list =label-style=))
           (params parameters))
    (when (member ar-conclusion features)
	(push `(linecolor . ,=colorname=) params)
	(setf label-style (list =label-style= =color= #\space)))
    ;; else (if *has-conclusion*
    ;;        (setf params (append =bold-params= params))) ...
    (when (member ar-invisible features)
      (push `(linecolor . ,=almost-white-name=) params))
    ;; else (if *has-conclusion*
    ;;        (setf params (append =bold-params= params))) ...
    (cond ((member ar-association features) (setf fromtip "|"))
	  ((member ar-injective features) (setf fromtip ">")))
    (when (member ar-nondet features)
	(setf curve 'nczigzag))
    (when (member ar-partial features)
	(push '(linestyle . "dashed") params))
    (when (member ar-functor features)
	(push '(arrowinset . "0") params))
    (when (member ar-surjective features)
	(setf totip ">>"))
    (unless (zerop curvature)
      (push `(arcangle . ,(format nil "~F" curvature)) params)
      (if (eq curve 'ncline)
	  (setf curve 'ncarc)))
    (let* ((shape (conc-string fromtip "-" totip))
	   (labelling
	    (when label `(naput(,@label-style,label))))
	   (catlabelling
	    (when catlabel `(nbput(,=label-style=,catlabel))))
	   (options (make-parameter-options params)))
    `(,curve,@options(,shape),seol
      (,(node-tag from))
      (,(node-tag to))
      ,@labelling
      ,@catlabelling
      ,seol)))))

(defparameter *magic-grid-height* -0.0d0)
(defparameter *magic-grid-factor* 1.0d0)
(defun make-grid (x y)
  (let ((w (units x))
	(h (units (+ (* y *magic-grid-factor*) *magic-grid-height*))))
;    #(rput "[B](0,0)"	(
    `#( (env psmatrix "[colsep=",w"] "),seol
        "\\\\[",h"] ",seol
	(env psmatrix "[colsep=",w"] ~ & ~ "),seol)))
(defun do-LaTeX-make-figure (fixup)
  "extract a LaTeX structure out of the internal representation of a figure"
  ;; should do something about reserving the size of it all
  (declare (ignore fixup)) ;; ???????
  (let ((w (units *max-x*))
	(h (units (+ (* *max-y* *magic-grid-factor*) *magic-grid-height*))))
  `(,@(mappend #'LaTeX-make-node *nodes*)
    ,@(mappend #'LaTeX-make-arrow *arrows*)
    (env psmatrix "[colsep=",w"] ~ & ~"),seol
    "\\\\*[",h"]",seol
    ;; (psframebox(...))
    )))
(defun LaTeX-make-figure (fig)
  "extract a LaTeX structure out of the internal representation of a figure"
  ; should do something about reserving the size of it all
  (using-figure fig
      (do-LaTeX-make-figure 0)))

#|    (if (zerop (figure-max-y fig))
	(progn
	  (node nil :y 1)
	  (normalize-figure)
	  `(,@(do-LaTeX-make-figure 1) "{~}\\\\*[-",=unit="]")) |#

; -----------------------------------------------------------------------------
;;; Main loop

(defun make-figure-file (name texbody)
  (clobber-file-if-different
   (make-figure-pn name)
   (with-output-to-string (*out*)
    (princ "\\documentclass[12pt]{book}
%\\usepackage[T1]{fontenc}
\\usepackage[utf8x]{inputenc}
\\usepackage{amsmath,amstext,amssymb}
\\usepackage{pstricks,pst-coil,pst-node,pst-eps}
" *out*)
    (make-prefix)
    (princ "\\begin{document}
\\thispagestyle{empty}
$" *out*)
    (LaTeX-out-many texbody)
    (princ "$
\\end{document}
" *out*))))

(defun LaTeX-out-figure-definition (fig)
  (let* ((name (car fig))
         (body (cdr fig))
         (texbody (LaTeX-make-figure body)))
    (LaTeX-out-many
     (LaTeX-newcommand name texbody))
    (make-figure-file name texbody)))

(defun make-all-figures ()
  (mapc #'LaTeX-out-figure-definition (reverse *figures*)))

(defun make-testallfigures ()
  (LaTeX-out-many
   (LaTeX-newcommand
    'testallfigures
    (mapcar #'(lambda (fig)
		`#("\\indent Figure {\\tt ",(string-downcase (car fig))"}"
		   " --- " ,(LaTeX-output-name (car fig))
		   ": \\\\*[1em]",seol
		   "\\hskip 5em {} "
		   "~~~~~~~~~{\\hbox{~}}~~~~~~~~~$ "
		   ,(LaTeX-invoke fig)
		   " $",seol
		   "\\\\[3em]",ueol))
	    (reverse *figures*)))))

(defparameter *global-ps-parameters*
 `((unit . ,=unit=)
   (nodesep . "4pt")
   (coilwidth . "0.10cm")
   (coilheight . "1.5")
   ("coilarmA" . "0.075cm")
   ("coilarmB" . "0.175cm")
   (coilaspect . "0")
   (coilinc . "10")
   (linearc . "1pt") ;; 0.02
   (arrowsize . "4pt")
   (tbarsize . "4pt")))

(defun make-newrgbcolor (name r g b)
  "define a RGB color for use with pst-col.sty"
  `#(newrgbcolor (,name) (,r #\space ,g #\space ,b),ueol ))
(defun make-definecolor (name r g b)
  "define a RGB color for use with color.sty"
  `#(definecolor (,name) ("rgb") (,r #\, ,g #\, ,b),ueol ))
(defun make-rgbcolor (name r g b)
  `#(,(make-newrgbcolor name r g b)
     ,(make-definecolor name r g b)))

(defun make-prefix () ; NIY
  (LaTeX-out-many
   `("%BEGIN IMAGE",ueol
     ,(apply #'make-rgbcolor =colorname= =color-rgb=)
     ,(apply #'make-rgbcolor =almost-white-name= =almost-white-rgb=)
     newcommand ,=color=
       (psset,(make-parameters (colorparams =colorname=)),ueol
        color(,=colorname=)),ueol
     newcommand ,=almost-white=
       (psset,(make-parameters (colorparams =almost-white-name=)),ueol
             color(,=almost-white-name=)),ueol
     newcommand "\\Pt[1]" (small (texttt ("#1")))
     psset,(make-parameters *global-ps-parameters*),ueol
     chardef mybackslash "=\"5C",ueol
     "%END IMAGE",ueol,ueol)))

(defun make-postfix () ; NIY
  (LaTeX-out-many
   `()))

(defun do-stuff ()
  (make-prefix)
  (make-all-figures)
  (make-testallfigures)
  (make-postfix))

; -----------------------------------------------------------------------------
;;; Registering figures

(defmacro register-figures (&rest figures)
  `(progn ,@(mapcar #'(lambda (x) `(register-figure ,@x)) figures)))

(defun do-register-figure (name fig)
  (push (cons name fig) *figures*))

(defmacro register-figure (name &body body)
  `(do-register-figure ',name
      (new-figure ,@body)))

;;; When all is said, do the job
(defun main (&rest ignored)
  (declare (ignore ignored))
  (let ((pn "build/out.tex"))
    (ensure-directories-exist pn)
    (clobber-file-if-different pn (with-output-to-string (*out*) (do-stuff)))
    t))
