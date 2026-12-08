(require :flip-it "flip-it.lisp")
(use-package :flip-it)

; (defun illegal-case (piece space) (= piece space))

;;; display of the solution
(defun print-answer-max (n move-table state-table &aux (max (aref move-table n)))
  (format t "Maximum number of moves: ~d~%" max)
  (loop do (flip-it-solver (aref state-table n))
        while (= max (aref move-table (decf n)))))

;;; search for the longest number of moves
(defun solve-max (board-size)
  (loop with max-state = (* (expt 2 (1- board-size)) board-size)
        with state-table = (make-array max-state)
        with space-table = (make-array max-state)
        with move-table = (make-array max-state :initial-element 0)
        ;;; queue initialization
        initially (loop for x below board-size
                        for board = (make-list board-size :initial-element t)
                        do (setf (nth x board) 'space
                                 (aref state-table x) board
                                 (aref space-table x) x))
        ;;; start the search
        with rear = board-size
        for front from 0 while (< front rear)
        for board = (aref state-table front)
        for space = (aref space-table front)
        do (dotimes (x board-size)
             (unless (illegal-case x space)
               (let ((new-board (move-piece 0 board (nth x board) (min x space) (max x space))))
                 (unless (find new-board state-table :test #'equal)
                   ;;; movement is possible
                   (setf (aref state-table rear) new-board
                         (aref space-table rear) x
                         (aref move-table rear) (1+ (aref move-table front)))
                   (incf rear)))))
        finally (format t "Total number of states: ~d~%" rear)
        (print-answer-max (1- rear) move-table state-table)))

(loop for x from 9 to 9 do (solve-max x))
