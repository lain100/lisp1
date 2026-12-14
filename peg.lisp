(defconstant jump-table
  #(((2 4))
    ((2 3))
    ((3 5) (4 7))
    ; ((2 1) (5 8) (6 10))
    ((6 10))
    ; ((2 0) (6 9) (7 11))
    ((6 9))
    ((3 2) (6 7) (8 13) (9 15))
    ((9 14) (10 16))
    ((4 2) (6 5) (10 15) (11 17))
    ; ((5 3) (9 10) (13 19))
    ((9 10))
    ((6 4) (10 11))
    ((6 3) (9 8))
    ; ((7 4) (10 9) (17 20))
    ((10 9))
    ((13 14))
    ((8 5) (14 15))
    ; ((9 6) (13 12) (15 16))
    ((9 6))
    ((9 5) (10 7) (14 13) (16 17))
    ; ((10 6) (15 14) (17 18))
    ((10 6))
    ((11 7) (16 15))
    ((17 16))
    ((13 8))
    ((17 11))))

(defconstant group
  #(0 1 3 1 0 3 2 3 1 0 1 0 2 3 2 3 2 3 2 1 0))

;;; constant numbers
(defconstant size 21)
(defconstant max-jump 19)

;;; board
(defvar *board* (make-array size :initial-element t))

;;; control modules
(defun get-peg (x) (aref *board* x))
(defun move-peg (&rest xs)
  (dolist (x xs) (setf (aref *board* x) (not (get-peg x)))))

(defun count-corner-peg ()
  (loop for x in '(0 1 12 18 19 20) count (get-peg x)))

(defun group2-exist ()
  (loop for x in '(6 12 14 16 18) thereis (get-peg x)))

(defun lower-value-sub (&rest lst)
  (loop for x below (length lst)
        when (get-peg (nth x lst)) sum (expt 2 x) into i
        finally (return (aref #(0 2 2 4 0 1 1 3) i))))

(defun lower-value (prev)
  (if (= (aref group prev) 3)
      (count-corner-peg)
      (loop for xs in '((0 1 2) (12 19 13) (18 20 17))
            sum (apply #'lower-value-sub xs))))

(defun print-board ()
  (apply #'format t "                    ~a───────~a
                      ＼  ／
                        ~a
                      ／  ＼
                    ~a───────~a
                  ／  ＼  ／  ＼
                ~a───────~a───────~a
              ／  ＼  ／  ＼  ／  ＼
            ~a───────~a───────~a───────~a
          ／  ＼  ／  ＼  ／  ＼  ／  ＼
~a───────~a───────~a───────~a───────~a───────~a───────~a
  ＼  ／                                  ＼  ／
    ~a                                       ~a~%"
    (mapcar (lambda (bool) (if bool '● '○)) (coerce *board* 'list))))

;; display procedure
(defun print-move (move)
  (loop for (from . to) in move
        for test = nil then t
        unless (= from to)
        do (format t "~@[]~*~][~d" test from)
        do (format t ",~d" to)
        finally (format t "]~%"))
  (apply #'move-peg (loop for x below (length *board*) collect x))
  (print-board)
  (loop for (from . to) in move
        for del = (loop for (del _to) in (aref jump-table from)
                        when (= to _to) return del)
        do (move-peg from del to)
        (print-board))
  (throw 'get-answer t))

;;; iterative deepening dfs (lower bound pruning method)
(defun id-search (n jc limit move)
  (unless (or (> (+ jc (lower-value (cdar move))) limit)
              (not (group2-exist)))
    (if (= n max-jump)
        (if (get-peg 6)
            (print-move (reverse move)))
        (dotimes (from size)
          ;; if there is a peg at 'from'
          (when (get-peg from)
            (loop for (del to) in (aref jump-table from)
                  ;; if there is a peg at 'del', and nothing at 'to'
                  when (and (get-peg del) (not (get-peg to))) do
                  ;; move peg
                  (move-peg from del to)
                  (id-search
                    (1+ n)
                    ;; the counter increases when the pegs are changed
                    (if (= from (cdar move)) jc (1+ jc))
                    limit
                    (cons (cons from to) move))
                  ;; undo
                  (move-peg from del to)))))))

(defun solve ()
  (catch 'get-answer
    (loop with (from del to) = '(14 9 6)
          ;; first move 14 -> 6
          initially (move-peg to from del to)
          for limit from (lower-value to) to max-jump
          do (format t "----- ~d -----~%" limit)
          (id-search 1 1 limit (list (cons from to))))))

(time (solve))
