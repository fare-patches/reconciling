;;;;; Diagrams for the thesis

;; Use metapict instead? http://soegaard.github.io/docs/metapict/metapict.html

#| "
TODO:
* Get it working (last working was 1.30)
* put hypotheses in bold with larger arrows,
 while conclusion is in color.
 only do this if there was any :type :*c* in the current diagram
* Guess a bounding box by approximate abstract interpretation,
 and put everything into a psframebox of the right size;
 use a light gray background fillcolor and/or a grid for debugging.
* The functorial arrows are not easy enough to distinguish from the other ones.
" |#

; -----------------------------------------------------------------------------
;;; Packaging stuff
(eval-when (:compile-toplevel :load-toplevel :execute)
  (setf *load-verbose* t)
  (load "fare")
  #+sbcl (require 'sb-posix))
(defpackage :figures
  (:use :fare :common-lisp)
  (:shadowing-import-from :common-lisp :the)
  #+clisp (:shadowing-import-from :fare :quit))
(in-package :figures)

; -----------------------------------------------------------------------------
;;; Optimization
(declaim (optimize (speed 1) (safety 3) (debug 3)))
#+clisp (setq custom:*warn-on-floating-point-contagion* nil)

; -----------------------------------------------------------------------------
;;; External parameters

(defparameter *output-file* "fig/.depend"
  "Output file")


; -----------------------------------------------------------------------------
;;; Work in progress: making individual ps/png/eps/epdf files

(defparameter *figure-infrastructure-version* 1
  "Increase this version so as to force rebuild of all figures
when the infrastructure is upgraded in ways that lead to different rendering.")
(defparameter *control-file* "figures.out"
  "This file contains the status of  ")
(defparameter *temporary-control-file* "figures.tmp"
  "This file gets updated with changes from ")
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
  #+sbcl (NIY) ;; use sb-posix:flock when implemented
  #-(or (and clisp unix syscalls) sbcl) (NIY))

(defun do-unlock-stream (s)
  #+(and clisp unix syscalls) (posix:stream-lock s nil :block t :shared nil)
  #-(or (and clisp unix syscalls)) (NIY))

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

(defun run-batch-program (program arguments)
  #+clisp (ext:run-program program
			   :arguments arguments
			   :input nil :output nil :wait t)
  #+sbcl (sb-ext:run-program program arguments
			     :output nil :input nil)
  #-(or clisp) (NIY))

(defun do-make-all-figure-files (log old-control-contents)
  (intern-old-control-contents old-control-contents)
  (update-required-figure-files)
  (write (make-control-contents) :stream log))

(defun make-all-figure-files ()
  (atomically-replacing-file
   *lock-file* *control-file* *temporary-control-file*
   'check-figures-file 'do-make-all-figure-files))

(defun intern-old-control-contents (old-control-contents)
  ;(NIY)
  old-control-contents
  (values))

(defun update-required-figure-files ()
  (cleanup-old-figures)
  (generate-new-figures))

(defun old-figure-valid-p (figure)
  ;(NIY)
  t)

(defun cleanup-old-figures ()
  ;(NIY)
  (maphash #'(lambda (key val)
	       (unless (old-figure-valid-p val)
		 (remhash key *old-figures*)))
	   *old-figures*)
  (values))

(defun generate-new-figures ()
  ;(NIY)
  (values))

(defun make-control-contents ()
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

; -----------------------------------------------------------------------------
;;; Internal stuff

(defconstant ueol #\newline
 "unsafe end-of-line for LaTeX")
(defconstant seol #(#\% #\newline)
 "safe end-of-line for LaTeX")
(defconstant feol "\\\\ " "forced end-of-line for LaTeX")

(defconstant =label-style= "\\black\\scriptstyle ")
(defconstant =colorname= "mycolor")
(defconstant =color= `#(#\\ ,=colorname= #\space))
(defconstant =colorparams=
  `((linecolor . ,=colorname=) (fillcolor . ,=colorname=)))
(defconstant =color-rgb= ;'(.5 .9 1)
  '(1 .4 .2))
(defconstant =bold= "\\mathbf")

(defconstant =unit-val= 1.33d0)
(defconstant =unit-unit= "cm")
(defconstant =unit= `#(,=unit-val= ,=unit-unit=))

(defun units (x) `#(,(* x =unit-val=) ,=unit-unit=))

;; Figures
(defparameter *figures* nil
  "list of figures `(,name.,figure)")

;; Global output
(defparameter *out* t
  "output stream for the program")
(defun call-with-output-file (f)
  "call f after creating"
  (with-open-file (s *output-file*
		     :direction :output
		     :if-exists :rename-and-delete)
    (unless s (error "Could not open output file"))
    (let ((*out* s))
      (funcall f))))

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
;  `("verb|",x"|")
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
(defun make-var-name (x) (conc-symbol :* x :*))
)
(defmacro defmystruct (struct &rest fields)
  "define a structure meant to save and restore a set of global parameters"
  (let ((name (spec->name struct))
	(field-names (mapcar #'spec->name fields))
	(field-inits (mapcar #'spec->init fields)))
    `(progn
       (defvar ,(make-var-name name))
       (defstruct ,struct ,@fields)
       ,@(mapcar #'(lambda (field init)
		    `(defvar ,(make-var-name field) ,init))
		field-names field-inits)
       (defun ,(conc-symbol :save- name) ()
	 (,(conc-symbol :make- name)
	  ,@(mapcan #'(lambda (field)
			(list (conc-keyword field)
			      (make-var-name field)))
		    field-names)))
       (defun ,(conc-symbol :save- name :-into)
	 (&optional (,name ,(make-var-name name)))
	 (setf
	  ,@(mapcan #'(lambda (field)
			(list `(,(conc-symbol name :- field) ,name)
			      (make-var-name field)))
		    field-names))
	 ,name)
       (defun ,(conc-symbol :restore- name) (,name)
	 (setf
	  ,@(mapcan #'(lambda (field)
			(list (make-var-name field)
			      `(,(conc-symbol name :- field) ,name)))
		    field-names))
	 (values))
       (defvar ,(make-var-name name) (,(conc-symbol :make- name)))
       )))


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

(defmacro call-with-figure (figure thunk &key save-back)
  `(progn
     (save-figure-into *figure*)
     (unwind-protect
	 (let ((*figure* ,figure))
	   (restore-figure *figure*)
	   ,(if save-back
		`(unwind-protect
		     (,thunk)
		   (save-figure-into *figure*))
	      `(,thunk)))
       (restore-figure *figure*))))
(defmacro with-figure (figure &body body)
  `(call-with-figure ,figure (lambda () ,@body) :save-back t))
(defmacro using-figure (figure &body body)
  `(call-with-figure ,figure (lambda () ,@body)))

(defmacro new-figure (&body body)
  (with-gensyms (figure)
     `(let ((,figure (make-figure)))
	(with-figure ,figure
	 ,@body
	 (normalize-figure)
	 ,figure))))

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
  (cdr (loop for x in parm nconc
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
	 (if (eq (node-type node) :c) `(,=color=)))) ; conclusion?
	;; else (if *has-conclusion* =bold=) ...
  `(rput"[B](",(node-x node)",",(- (node-y node))")"
    (_Rnode(,(node-tag node))(,@attribute,(node-label node)))
    ,seol)))

(defun arrow-type->features (type)
  (coerce (string-downcase (stuff->string (or type ""))) 'list))

(defun LaTeX-make-arrow (ar)
  (with-slots (type curvature parameters from to label catlabel curve) ar
    (let* ((features (arrow-type->features type))
	   (fromtip "")
	   (totip ">")
	   (curve (or curve 'ncline))
	   (label-style (list =label-style=)))
    (when (member ar-conclusion features)
	(push `(linecolor . ,=colorname=) parameters)
	(setf label-style (list =label-style= =color=)))
    ;; else (if *has-conclusion*
    ;;        (setf parameters (append =bold-parameters= parameters))) ...
    (cond ((member ar-association features) (setf fromtip "|"))
	  ((member ar-injective features) (setf fromtip ">")))
    (when (member ar-nondet features)
	(setf curve 'nczigzag))
    (when (member ar-partial features)
	(push '(linestyle . "dashed") parameters))
    (when (member ar-functor features)
	(push '(arrowinset . "0") parameters))
    (when (member ar-surjective features)
	(setf totip ">>"))
    (unless (zerop curvature)
      (push `(arcangle . ,(format nil "~F" curvature)) parameters)
      (if (eq curve 'ncline)
	  (setf curve 'ncarc)))
    (let* ((shape (conc-string fromtip "-" totip))
	   (labelling
	    (when label `(naput(,@label-style,label))))
	   (catlabelling
	    (when catlabel `(nbput(,=label-style=,catlabel))))
	   (options (make-parameter-options parameters)))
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
  ; should do something about reserving the size of it all
  (declare (ignorable fixup)) ;; meant to manage size?
  (let ((w (units *max-x*))
	(h (units (+ (* *max-y* *magic-grid-factor*) *magic-grid-height*))))
  `(,@(mappend #'LaTeX-make-node *nodes*)
    ,@(mappend #'LaTeX-make-arrow *arrows*)
    (env psmatrix "[colsep=",w"] ~ & ~"),seol
    "\\\\*[",h"]",seol
;    (psframebox(...))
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

(defun LaTeX-out-figure-definition (fig)
  (let ((name (car fig))
	(body (cdr fig)))
    (LaTeX-out-many
     (LaTeX-newcommand name (LaTeX-make-figure body)))))

(defun make-all-figures ()
  (mapc #'LaTeX-out-figure-definition (reverse *figures*)))

(defun make-testallfigures ()
  (LaTeX-out-many
   (LaTeX-newcommand
    'testallfigures
    (mapcar #'(lambda (fig) `#("Figure ",(LaTeX-output-name (car fig))
			       ": ",seol
			       "$",(LaTeX-invoke fig)"$",seol
			       "\\\\ {\\tiny foo} \\\\[0.5cm]",ueol))
	    (reverse *figures*)))))

(defparameter global-ps-parameters
 `((unit . ,=unit=)
   (nodesep . "4pt")
   (coilwidth . "0.10cm")
   (coilheight . "1.5")
   ("coilarmA" . "0.075cm")
   ("coilarmB" . "0.175cm")
   (coilaspect . "0")
   (coilinc . "10")
   (linearc . "0.02")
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
     newcommand (#\\ ,=colorname=)
       (psset,(make-parameters =colorparams=),ueol
        color(,=colorname=)),ueol
     psset,(make-parameters global-ps-parameters),ueol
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

(defun write-stuff ()
  (call-with-output-file #'do-stuff))

; -----------------------------------------------------------------------------
;;; Registering figures

(defmacro register-figures (&rest figures)
  ;`(progn ,@(mapcar #'(lambda (x) `(register-figure ,@x)) figures)))
  `(mapmacro register-figure ,figures))

(defun do-register-figure (name fig)
  (push (cons name fig) *figures*))

(defmacro register-figure (name &body body)
  `(do-register-figure ',name
      (new-figure ,@body)))

; -----------------------------------------------------------------------------
;;; And now for the figures themselves

(register-figures
 (coiltest
  (node 1 :label "A")
  (node 2 :label "B" :x 1)
  (node 3 :label "A" :y 1)
  (node 4 :label "B" :x 3 :y 1)
  (ar :type :can :from 1 :to 2 :catlabel "f")
  (ar :type :can :from 3 :to 4 :catlabel "f"))
 (functor-in-category
  (node 1 :label "A")
  (node 2 :label "B")
  (ar :type :f :from 1 :to 2 :label "f" :catlabel "C"))
 (functor-in-category-2
  (node 1 :label "A")
  (node 2 :label "B")
  (node 3 :label "" :y 1)
  (ar :type :f :from 1 :to 2 :label "f" :catlabel "C"))
 (implementation-1
  (node 1 :label "A" :x 1 :y 0)
  (node 2 :label "O" :x 0 :y 1)
  (node 3 :label "C" :x 1 :y 2)
  (ar :type :f :from 2 :to 1 :label "\\phi")
  (ar :type :fi :from 2 :to 3 :label "j"))
 (implementation-2
  (node 1 :label "A" :x 1 :y 0)
  (node 3 :label "C" :x 1 :y 2)
  (ar :type :pf :from 3 :to 1 :label "\\Phi"))
 (implementation-3
  (node 1 :label "A" :x 1 :y 0)
  (node 2 :label "O" :x 0 :y 1)
  (node 3 :label "C" :x 1 :y 2)
  (ar :type :f :from 2 :to 1 :label "\\phi")
  (ar :type :fi :from 2 :to 3 :label "j")
  (ar :type :cpf :from 3 :to 1 :label "\\Phi"))
 (observable-state-1
  (node 1 :label "a" :x 1 :y 0)
  (node 2 :label "o" :x 0 :y 1)
  (node 3 :label "c" :x 1 :y 2)
  (ar :type :af :from 2 :to 1 :catlabel "\\phi")
  (ar :type :afi :from 2 :to 3 :catlabel "j")
  (ar :type :capf :from 3 :to 1 :catlabel "\\Phi"))
 (completeness
  (node 1 :label "a")
  (node 2 :label "c" :type :c :y 1)
  (node 3 :label "c'" :type :c :y 1)
  (node 4 :label "a'" :y 0)
  (ar :type :capf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type :c :from 2 :to 3 :catlabel "C")
  (ar :type :capf :from 3 :to 4 :catlabel "\\Phi")
  (ar :type nil :from 1 :to 4 :catlabel "A"))
 (totality
  (node 1 :label "a")
  (node 2 :label "c" :type :c :y 1)
  (ar :type :capf :from 2 :to 1 :catlabel "\\Phi"))
 (fullness
  (node 1 :label "a")
  (node 2 :label "c" :y 1)
  (node 3 :label "c'" :y 1)
  (node 4 :label "a'" :y 0)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type :c :from 2 :to 3 :catlabel "C")
  (ar :type :apf :from 3 :to 4 :catlabel "\\Phi")
  (ar :type nil :from 1 :to 4 :catlabel "A"))
 (local-completeness
  (node 1 :label "a")
  (node 2 :label "c" :y 1)
  (node 3 :label "c'" :type :c :y 1)
  (node 4 :label "a'" :y 0)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type :c :from 2 :to 3 :catlabel "C")
  (ar :type :capf :from 3 :to 4 :catlabel "\\Phi")
  (ar :type nil :from 1 :to 4 :catlabel "A_1"))
 (advance-preservation
  (node 1 :label "a" :y 0.5)
  (node 2 :label "c" :y 2)
  (node 3 :label "c'" :type :c :y 2 :x 1.5)
  (node 4 :label "a''" :y 0 :x 1.5)
  (node 5 :label "a'" :type :c :y 1 :x 1.5)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type :c :from 2 :to 3 :catlabel "C")
  (ar :type :capf :from 3 :to 5 :catlabel "\\Phi")
  (ar :type nil :from 1 :to 4 :catlabel "A^+")
  (ar :type :c :from 1 :to 5 :catlabel "A^+"))
 (safety
  (node 1 :label "a")
  (node 2 :label "c" :y 1)
  (node 3 :label "c'" :y 1)
  (node 4 :label "a'" :y 0)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 2 :to 3 :catlabel "C")
  (ar :type :apf :from 3 :to 4 :catlabel "\\Phi")
  (ar :type :c :from 1 :to 4 :catlabel "A"))
 (soundness
  (node 1 :label "a")
  (node 2 :label "c" :x 0.5 :y 1.2)
  (node 3 :label "c'" :y 1.2)
  (node 4 :label "c''" :type :c :y 1.2)
  (node 5 :label "a''" :x 3 :y 0 :type :c)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 2 :to 3 :catlabel "C")
  (ar :type :c :from 3 :to 4 :catlabel "C_0")
  (ar :type :capf :from 4 :to 5 :catlabel "\\Phi")
  (ar :type :c :from 1 :to 5 :catlabel "A"))
 (liveness
  (node 1 :label "a")
  (node 2 :label "c" :y 1.5)
  (node 3 :label "c_1" :x 1 :y 1.5)
  (node 4 :label "c_2" :x 2 :y 1.5)
  (node 5 :label "c_n" :x 4 :y 1.5)
  (node 6 :label "" :x 5 :y 1.5)
  (node 7 :label "c'" :x 3 :y 1 :type :c)
  (node 8 :label "a'" :x 3 :y 0 :type :c)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 2 :to 3 :catlabel "C^+")
  (ar :type nil :from 3 :to 4 :catlabel "C^+")
  (ar :type nil :from 4 :to 5 :parameters '(("linestyle" . "dotted")))
  (ar :type nil :from 5 :to 6 :parameters '(("linestyle" . "dotted")))
  (ar :type :c :from 2 :to 7 :curvature +12)
  (ar :type :c :from 7 :to 5 :curvature +12)
  (ar :type :capf :from 7 :to 8 :catlabel "\\Phi")
  (ar :type :c :from 1 :to 8 :catlabel "A^+"))
 (strong-liveness
  (node 1 :label "a")
  (node 2 :label "c" :y 1.5)
  (node 3 :label "c_1" :x 1 :y 1.5)
  (node 4 :label "c_2" :x 2 :y 1.5)
  (node 5 :label "c_n" :x 4 :y 1.5)
  (node 6 :label "" :x 5 :y 1.5)
  (node 7 :label "c_m" :x 3 :y 1.5 :type :c)
  (node 8 :label "a'" :x 3 :y 0 :type :c)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 2 :to 3 :catlabel "C_1")
  (ar :type nil :from 3 :to 4 :catlabel "C_1")
  (ar :type :c :from 4 :to 7 :parameters '(("linestyle" . "dotted")))
  (ar :type :c :from 7 :to 5 :parameters '(("linestyle" . "dotted")))
  (ar :type nil :from 5 :to 6 :parameters '(("linestyle" . "dotted")))
  (ar :type :capf :from 7 :to 8 :catlabel "\\Phi")
  (ar :type :c :from 1 :to 8 :catlabel "A^+"))
 (migration
  (node 1 :label "a")
  (node 2 :label "c" :x 0.5 :y 1.2)
  (node 3 :label "c'" :y 1.2)
  (node 4 :label "c''" :type :c :y 1.2)
  (node 5 :label "a''" :x 3 :y 0 :type :c)
  (node 6 :label "k" :type :c :y 1.2)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 2 :to 3 :catlabel "C")
  (ar :type :c :from 3 :to 4 :catlabel "C")
  (ar :type :capf :from 4 :to 5 :catlabel "\\Phi")
  (ar :type :c :from 1 :to 5 :catlabel "A")
  (ar :type :capf :from 6 :to 5 :catlabel "\\Psi"))
 (migration-opt
  (node 1 :label "a")
  (node 2 :label "c" :x 0.5 :y 1.2)
  (node 3 :label "c'" :y 1.2)
  (node 4 :label "c''" :type :c :y 1.2)
  (node 5 :label "a''" :x 3 :y 0 :type :c)
  (node 6 :label "k" :type :c :y 1.2)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 2 :to 3 :catlabel "C")
  (ar :type :c :from 3 :to 4 :catlabel "C")
  (ar :type :capf :from 4 :to 5 :catlabel "\\Phi")
  (ar :type :c :from 1 :to 5 :catlabel "A")
  (ar :type :can :from 4 :to 6 :catlabel "M") ; curve this coil if you can!
  (ar :type :capf :from 6 :to 5 :catlabel "\\Psi"))
 (migration-opt-2
  (node 1 :label "a")
  (node 2 :label "c" :x 0.5 :y 1.2)
  (node 3 :label "c'" :y 1.2)
  (node 4 :label "c''" :type :c :y 1.2)
  (node 5 :label "a''" :x 3 :y 0 :type :c)
  (node 6 :label "k" :type :c :y 1.2)
  (node 7 :label "c,\\Phi" :x 0.5 :y 2.4)
  (node 8 :label "c',\\Phi" :y 2.4)
  (node 9 :label "c'',\\Phi" :type :c :y 2.4)
  (node 10 :label "k,\\Psi" :type :c :y 2.4)
  (ar :type :apf :from 2 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 2 :to 3 :catlabel "C")
  (ar :type :c :from 3 :to 4 :catlabel "C")
  (ar :type :capf :from 4 :to 5 :catlabel "\\Phi")
  (ar :type :c :from 1 :to 5 :catlabel "A")
  (ar :type :can :from 4 :to 6 :catlabel "M") ; curve this coil if you can!
  (ar :type :capf :from 6 :to 5 :catlabel "\\Psi")
  (ar :type :apf :from 7 :to 2)
  (ar :type :apf :from 8 :to 3)
  (ar :type :capf :from 9 :to 4)
  (ar :type :capf :from 10 :to 6)
  (ar :type nil :from 7 :to 8 :catlabel "D")
  (ar :type :c :from 8 :to 9 :catlabel "D")
  (ar :type :c :from 9 :to 10 :catlabel "D"))
 (migration-opt-3
  (node 1 :label "a")
  (node 2 :label "c,\\Phi" :x 0.5 :y 1.2)
  (node 3 :label "c',\\Phi" :y 1.2)
  (node 4 :label "c'',\\Phi" :type :c :y 1.2)
  (node 5 :label "a''" :x 3 :y 0 :type :c)
  (node 6 :label "k,\\Psi" :type :c :y 1.2)
  (ar :type :apf :from 2 :to 1 :catlabel "X")
  (ar :type nil :from 2 :to 3 :catlabel "D")
  (ar :type :c :from 3 :to 4 :catlabel "D")
  (ar :type :capf :from 4 :to 5 :catlabel "X")
  (ar :type :c :from 1 :to 5 :catlabel "A")
  (ar :type :c :from 4 :to 6 :catlabel "D")
  (ar :type :capf :from 6 :to 5 :catlabel "X"))
 (transitivity
  (node 1 :label "c")
  (node 2 :label "c'")
  (node 3 :label "c''")
  (ar :type nil :from 1 :to 2)
  (ar :type nil :from 2 :to 3)
  (ar :type :c :from 1 :to 3 :curvature -30))
 (commutative-diagram
  (node 1 :label "X" :x 0 :y 1)
  (node 2 :label "Y" :x 1 :y 0)
  (node 3 :label "Z" :x 2 :y 1)
  (ar :type nil :from 1 :to 2 :label "f")
  (ar :type nil :from 2 :to 3 :label "g")
  (ar :type nil :from 1 :to 3 :label "h"))
 (implementation-composition
  (node 1 :label "A" :x 2 :y 0)
  (node 2 :label "O" :x 1 :y 1)
  (node 3 :label "C" :x 2 :y 2)
  (node 4 :label "O'" :x 1 :y 3)
  (node 5 :label "C'" :x 2 :y 4)
  (node 6 :label "O''" :x 0 :y 2 :type :c)
  (ar :type :f :from 2 :to 1 :label "\\phi")
  (ar :type :fi :from 2 :to 3 :label "j")
  (ar :type :pf :from 3 :to 1 :label "\\Phi")
  (ar :type :f :from 4 :to 3 :label "\\phi'")
  (ar :type :fi :from 4 :to 5 :label "j'")
  (ar :type :pf :from 5 :to 3 :label "\\Phi'")
  (ar :type :cf :from 6 :to 2 :label "\\phi_1")
  (ar :type :cfi :from 6 :to 4 :label "j_1")
  (ar :type :cf :from 6 :to 1 :label "\\phi''" :curvature 45)
  (ar :type :cfi :from 6 :to 5 :label "j''" :curvature -45)
  (ar :type :cpf :from 5 :to 1 :label "\\Phi''" :curvature -45))
 (fault-tolerance
  (node 1 :label "a" :x 1 :y 0)
  (node 2 :label "a''" :x 3 :y 0)
  (node 3 :label "c" :x 1 :y 1.2)
  (node 4 :label "c'" :x 2 :y 1.2)
  (node 5 :label "c''" :x 3 :y 1.2)
  (node 6 :label "" :x 4 :y 1.2)
  (node 7 :label "x_0" :x 1.75 :y 2.4)
  (node 8 :label "c_0" :x 1 :y 3.0)
  (node 9 :label "x_1" :x 2.75 :y 2.4)
  (node 10 :label "" :x 3.75 :y 2.4)
  (ar :type nil :from 1 :to 2 :catlabel "A")
  (ar :type :apf :from 3 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 3 :to 4 :catlabel "C")
  (ar :type nil :from 4 :to 5 :catlabel "C")
  (ar :type :apf :from 5 :to 2 :catlabel "\\Phi")
  (ar :type nil :from 5 :to 6 :parameters '(("linestyle" . "dotted")))
  (ar :type nil :from 4 :to 7 :catlabel "E" :curve 'nccurve
      	:parameters '(("angleA" . "-10") ("angleB" . "170")))
  (ar :type nil :from 7 :to 9 :catlabel "C")
  (ar :type :apf :from 8 :to 1 :catlabel "\\Phi" :curvature +30)
  (ar :type nil :from 8 :to 9 :catlabel "C" :curvature -30)
  (ar :type nil :from 9 :to 10 :parameters '(("linestyle" . "dotted"))))
 (fault-tolerance-1
  (node 1 :label "a" :x 1 :y 0)
  (node 2 :label "a''" :x 3 :y 0)
  (node 3 :label "c" :x 1 :y 1.2)
  (node 4 :label "c'" :x 2 :y 1.2)
  (node 5 :label "" :x 3 :y 1.2)
  (node 6 :label "c_0" :type :c :x 1 :y 3.0)
  (node 7 :label "x_0" :x 1.75 :y 2.4)
  (node 8 :label "x_1" :y 2.4)
  (node 9 :label "x_2" :y 2.4)
  (node 10 :label "x_n" :x 5.5 :y 2.4)
  (node 11 :label "" :y 2.4)
  (ar :type nil :from 1 :to 2 :catlabel "A")
  (ar :type :apf :from 3 :to 1 :catlabel "\\Phi")
  (ar :type nil :from 3 :to 4 :catlabel "C")
  (ar :type nil :from 4 :to 5 :parameters '(("linestyle" . "dotted")))
  (ar :type nil :from 4 :to 7 :catlabel "E" :curve 'nccurve
      	:parameters '(("angleA" . "-10") ("angleB" . "170")))
  (ar :type nil :from 7 :to 8 :catlabel "C")
  (ar :type nil :from 8 :to 9 :catlabel "C")
  (ar :type nil :from 9 :to 10 :parameters '(("linestyle" . "dotted")))
  (ar :type nil :from 10 :to 11 :parameters '(("linestyle" . "dotted")))
  (ar :type :capf :from 6 :to 1 :catlabel "\\Phi" :curvature +30)
  (ar :type :c :from 6 :to 10 :catlabel "C" :curvature -15))
 (optimistic-evaluation
  (node 1 :label "a" :x 0 :y 0.25)
  (node 2 :label "a_0" :x 1 :y 0.75)
  (node 3 :label "a_2" :x 3 :y 0.75)
  (node 4 :label "a'" :x 4 :y 0.75)
  (node 5 :label "a''" :x 4.75 :y 0)
  (node 6 :label "c" :x 0 :y 2.25)
  (node 7 :label "c_0" :x 1 :y 1.75)
  (node 8 :label "c_1" :x 2 :y 1.75)
  (node 9 :label "c_2" :x 3 :y 1.75)
  (node 10 :label "c'" :x 4 :y 2.25)
  (node 11 :label "x_0" :x 2 :y 2.75)
  (node 12 :label "c''" :x 4.75 :y 2.75)
  (ar :type nil :from 1 :to 2 :catlabel "A")
  (ar :type nil :from 2 :to 3 :catlabel "A")
  (ar :type nil :from 3 :to 4 :catlabel "A")
  (ar :type nil :from 1 :to 5 :catlabel "A" :curvature +5)
  (ar :type :apf :from 6 :to 1 :catlabel "\\Psi")
  (ar :type nil :from 6 :to 7 :catlabel "E")
  (ar :type nil :from 7 :to 8 :catlabel "C")
  (ar :type nil :from 8 :to 9 :catlabel "C")
  (ar :type nil :from 9 :to 10 :catlabel "E")
  (ar :type nil :from 8 :to 11 :catlabel "E" :curve 'nccurve
      	:parameters '(("angleA" . "-10") ("angleB" . "170")))
  (ar :type nil :from 11 :to 12 :catlabel "E")
  (ar :type :apf :from 7 :to 2 :catlabel "\\Phi")
  (ar :type :apf :from 9 :to 3 :catlabel "\\Phi")
  (ar :type :apf :from 10 :to 4 :catlabel "\\Psi")
  (ar :type :apf :from 12 :to 5 :catlabel "\\Psi"))
 (compilation-1
  (node 1 :label "A" :x 0 :y 0)
  (node 2 :label "C" :x 0 :y 1)
  (ar :type :pf :from 2 :to 1 :catlabel "\\Phi"))
 (compilation-2
  (node 1 :label "S" :x 0 :y 1)
  (node 2 :label "A" :x 1 :y 0)
  (node 3 :label "C" :x 2 :y 1.5)
  (ar :type :f :from 1 :to 2 :label "\\Sigma" :curvature 15)
  (ar :type :pf :from 3 :to 2 :label "\\Phi" :curvature -15))
 (compilation-3
  (node 1 :label "S" :x 0 :y 2)
  (node 2 :label "U" :x 1 :y 1)
  (node 3 :label "A" :x 1 :y 0)
  (node 4 :label "C" :x 2 :y 2.5)
  (ar :type :f :from 1 :to 3 :label "\\Sigma" :curvature 40)
  (ar :type :f :from 1 :to 2 :label "\\Sigma_U" :curvature 5)
  (ar :type :f :from 2 :to 3 :label "\\mtsf{Gap}")
  (ar :type :pf :from 4 :to 3 :label "\\Phi" :curvature -40)
  (ar :type :pf :from 4 :to 2 :label "\\Phi_U" :curvature -5))
 (compilation-4
  (node 1 :label "S" :x 0 :y 2)
  (node 2 :label "U" :x 1 :y 1)
  (node 3 :label "A" :x 1 :y 0)
  (node 4 :label "C" :x 2 :y 2.5)
  (node 5 :label "X" :x 1.5 :y 3.5)
  (ar :type :f :from 1 :to 3 :label "\\Sigma" :curvature 40)
  (ar :type :f :from 1 :to 2  :curvature 5)
  (ar :type :f :from 2 :to 3 :label "\\mtsf{Gap}")
  (ar :type :pf :from 4 :to 3 :label "\\Phi" :curvature -40)
  (ar :type :pf :from 4 :to 2 :curvature -5)
  (ar :type :f :from 5 :to 4 :label "\\mtsf{Run}" :catlabel "RT" :curvature -5)
; (ar :type :f :from 5 :to 2 :curvature 12.5)
  (ar :type :n :from 1 :to 5 :label "\\mtsf{Compile}" :catlabel "CT"))
 (abstract-interpretation
  (node 1 :label "S" :x 0 :y 3)
  (node 2 :label "A" :x 0 :y 1)
  (node 3 :label "T" :x 0 :y 0)
  (node 4 :label "S_\\tau" :x 1 :y 3.5)
  (node 5 :label "A_\\tau" :x 1 :y 1.5)
  (node 6 :label "U_\\tau" :x 2 :y 2.5)
  (node 7 :label "C" :x 2 :y 4)
  (ar :type :f :from 1 :to 2)
  (ar :type :f :from 2 :to 3)
  (ar :type :if :from 4 :to 1)
  (ar :type :if :from 5 :to 2)
  (ar :type :f :from 4 :to 5)
  (ar :type :f :from 4 :to 6)
  (ar :type :f :from 6 :to 5)
  (ar :type :pf :from 7 :to 6))
 (non-linear-tower
  (node 1 :label "S_1" :x 1 :y 4)
  (node 2 :label "S_2" :x 0 :y 3)
  (node 3 :label "S_2'" :x 2 :y 3)
  (node 4 :label "S_3" :x 0 :y 2)
  (node 5 :label "S_3'" :x 2 :y 2)
  (node 6 :label "S_4" :x 1 :y 1)
  (node 7 :label "S_5" :x 1 :y 0)
  (ar :type :f :from 1 :to 2)
  (ar :type :f :from 1 :to 3)
  (ar :type :f :from 2 :to 4)
  (ar :type :f :from 3 :to 5)
  (ar :type :f :from 4 :to 6)
  (ar :type :f :from 5 :to 6)
  (ar :type :f :from 6 :to 7))
 (aop-1
  (node 1 :label "A_1" :x 0 :y 0)
  (node 2 :label "A_2" :x 2 :y 0)
  (node 3 :label "A_3" :x 4 :y 0)
  (node 4 :label "C" :x 2 :y 1.5)
  (ar :type :f :from 4 :to 1 :label "\\Phi_1")
  (ar :type :f :from 4 :to 2 :label "\\Phi_2")
  (ar :type :f :from 4 :to 3 :label "\\Phi_3"))
 (aop-2
  (node 1 :label "a_1" :x 0 :y 0)
  (node 2 :label "a_2" :x 2 :y 0)
  (node 3 :label "a_3" :x 4 :y 0)
  (node 4 :label "c" :type :c :x 2 :y 1.5)
  (ar :type :af :from 4 :to 1 :label "\\Phi_1")
  (ar :type :af :from 4 :to 2 :label "\\Phi_2")
  (ar :type :af :from 4 :to 3 :label "\\Phi_3"))
 (ar-p
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 1)
  (node 3 :label "Z" :x 1 :y 2))
 (ar-k
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type nil :from 1 :to 2))
 (ar-klabel
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type nil :from 1 :to 2 :label "\\phi"))
 (ar-klabelinv
  (node 1 :label "X" :x 2 :y 0)
  (node 2 :label "Y" :x 0 :y 0)
  (ar :type nil :from 1 :to 2 :label "\\phi"))
 (ar-kcatlabel
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type nil :from 1 :to 2 :catlabel "C"))
 (ar-ka
  (node 1 :label "x" :x 0 :y 0)
  (node 2 :label "y" :x 2 :y 0)
  (ar :type :a :from 1 :to 2 :catlabel "\\phi"))
 (ar-kc
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type :c :from 1 :to 2 :label "\\phi" :catlabel "C"))
 (ar-kc-p
  (node 1 :label "x" :x 0 :y 0)
  (node 2 :type :c :label "y" :x 2 :y 0)
  (ar :type :c :from 1 :to 2 :catlabel "<"))
 (ar-kf
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type :f :from 1 :to 2 :catlabel "C"))
 (ar-kn
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type :n :from 1 :to 2))
 (ar-kp
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type :p :from 1 :to 2))
 (ar-ki
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type :i :from 1 :to 2))
 (ar-ks
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type :s :from 1 :to 2))
 (ar-kcurved
  (node 1 :label "X" :x 0 :y 0)
  (node 2 :label "Y" :x 2 :y 0)
  (ar :type nil :from 1 :to 2 :curvature -30))
 (ar-kdotted-1
  (node 1 :label "X_0")
  (node 2 :label "X_1" :x 1.5)
  (node 3 :label "" :x 3)
  (ar :type :f :from 1 :to 2)
  (ar :from 2 :to 3 :parameters '(("linestyle" . "dotted"))))
 (ar-kdotted-2
  (node 1 :label "X_0")
  (node 2 :label "X_1" :x 1.5)
  (node 3 :label "X_n" :x 3)
  (node 4 :label "" :x 4.5)
  (ar :type :f :from 1 :to 2)
  (ar :from 2 :to 3 :parameters '(("linestyle" . "dotted")))
  (ar :from 3 :to 4 :parameters '(("linestyle" . "dotted"))))
)

;;; When all is said, do the job
(write-stuff)

#|
(and (compile-file "figures") (load "figures"))
|#
