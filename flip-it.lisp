(provide :flip-it)
(defpackage :flip-it (:use :cl))
(in-package :flip-it)
(export '(illegal-case print-board move-piece print-answer solve-id flip-it-solver))

;;; unmovable board
(defun illegal-case (piece space)
  (<= (1- space) piece (1+ space)))

;;; display the board
(defun print-board (board)
  (let ((code '((nil . "◯") (t . "●") (space . "↑"))))
    (dolist (piece board (terpri))
      (format t "~A " (cdr (assoc piece code))))))

(defun move-piece (n board piece start end)
  (cond  ((null board) nil)
         ((or (= n start) (= n end))
          (cons (if (eq (car board) 'space) piece 'space)
                (move-piece (1+ n) (cdr board) piece start end)))
         ((< start n end)
          (cons (not (car board))
                (move-piece (1+ n) (cdr board) piece start end)))
         (t (cons (car board)
                  (move-piece (1+ n) (cdr board) piece start end)))))

;;; display the procedure
(defun print-answer (board history)
  (let ((s (caar history))
        (p (cdar history)))
    (if history
        (print-answer (move-piece 0 board (nth p board) (min p s) (max p s))
                      (cdr history)))
    (print-board board)))

(defun solve-id (n limit board space history)
  (if (= limit n)
      (when (zerop (count nil board))
        (print-answer board history)
        (throw 'find-answer t))
      (dotimes (x (length board))
        (unless (or (eql (cdar history) x)
                    (illegal-case x space))
                    
          ;; 移動可能
          (solve-id (1+ n)
                    limit
                    (move-piece 0 board (nth x board) (min x space) (max x space))
                    x
                    (cons (cons x space) history))))))

;;; solve flip-it
(defun flip-it-solver (start)
  (catch 'find-answer
         (dotimes (limit 20)
           (format t "***** ~D exploring the procedure~%" (1+ limit))
           (solve-id 0 (1+ limit) start (position 'space start) nil))))

; (flip-it-solver '(space nil nil nil nil nil))
; (flip-it-solver '(nil nil space nil nil nil))
; (flip-it-solver '(nil space t nil nil nil nil))
; (flip-it-solver '(nil space t t t nil nil nil))
