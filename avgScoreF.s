.data 

orig: .space 100	# In terms of bytes (25 elements * 4 bytes each)
sorted: .space 100

str0: .asciiz "Enter the number of assignments (between 1 and 25): "
str1: .asciiz "Enter score: "
str2: .asciiz "Original scores: "
str3: .asciiz "Sorted scores (in descending order): "
str4: .asciiz "Enter the number of (lowest) scores to drop: "
str5: .asciiz "Average (rounded down) with dropped scores removed: "
str6: .asciiz "All scores dropped!\n"

.text 

main: 
	addi $sp, $sp, -4
	sw $ra, 0($sp)

read_numScores:
	la $a0, str0 
	li $v0, 4 
	syscall 
	li $v0, 5
	syscall
	
	blt $v0, 1, read_numScores  # <1
	bgt $v0, 25, read_numScores # >25
	
	move $s0, $v0               # S0 : # of tests
	move $t0, $0
	la $s1, orig
	la $s2, sorted

loop_in:
	li $v0, 4 
	la $a0, str1 
	syscall 
	sll $t1, $t0, 2             # t0 x 4 (byte offset)
	add $t1, $t1, $s1
	li $v0, 5                   # reads #
	syscall
	sw $v0, 0($t1)
	addi $t0, $t0, 1            # puts # in t1
	bne $t0, $s0, loop_in
	
	move $a0, $s0               # a0 : # of scores
	jal selSort
	
	li $v0, 4 
	la $a0, str2 
	syscall
	move $a0, $s1               # a0 : origin
	move $a1, $s0               # a1 : # of scores
	jal printArray
                                # ----
	li $v0, 4 
	la $a0, str3 
	syscall 
	move $a0, $s2
	move $a1, $s0
	jal printArray
	
read_drop:                      # low scores drop / compute average
	li $v0, 4 
	la $a0, str4 
	syscall 
	li $v0, 5
	syscall
	
	blt $v0, 0, read_drop
	bgt $v0, $s0, read_drop
	beq $v0, $s0, all_dropped
	
	move $t2, $v0
	move $a1, $t2
	sub $a1, $s0, $a1
	move $t3, $a1
	move $a0, $s2
	jal calcSum
	
	move $t4, $v0
	div $t4, $t3
	mflo $t5

	li $v0, 4
	la $a0, str5
	syscall

	li $v0, 1
	move $a0, $t5
	syscall

	li $v0, 11
	li $a0, 10
	syscall
	j end

all_dropped:
	li $v0, 4
	la $a0, str6
	syscall

end:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	li $v0, 10 
	syscall
	
	
printArray:
	move $t0, $zero
	move $t4, $a0
	move $t5, $a1

print_loop:
	beq $t0, $t5, print_done
	sll $t1, $t0, 2
	add $t2, $t4, $t1
	lw $t3, 0($t2)

	li $v0, 1
	move $a0, $t3
	syscall

	li $v0, 11
	li $a0, 32
	syscall

	addi $t0, $t0, 1
	j print_loop

print_done:
	li $v0, 11
	li $a0, 10
	syscall
	jr $ra
	
	
selSort:
	la $t0, orig
	la $t1, sorted
	move $t2, $zero
	move $t9, $a0       # t9 = n (array length)

copy_loop:                           # copies origin to sorted
	beq $t2, $t9, sort_outer_init
	sll $t3, $t2, 2                  # compute offset
	add $t4, $t0, $t3
	add $t5, $t1, $t3
	lw $t6, 0($t4)
	sw $t6, 0($t5)
	addi $t2, $t2, 1
	j copy_loop

sort_outer_init:
	move $t2, $zero

sort_outer:
	addi $t7, $t9, -1         # i >= n-1
	bge $t2, $t7, sort_done

	move $t3, $t2             # t3 = max value
	addi $t4, $t2, 1          # t4 = j/i+1

sort_inner:
	bge $t4, $t9, do_swap     # t4 >= t9

	sll $t5, $t4, 2
	add $t6, $t1, $t5
	lw $t7, 0($t6)            # t7 = sorted

	sll $t5, $t3, 2
	add $t8, $t1, $t5
	lw $t6, 0($t8)            # t6 = sorted(max)

	ble $t7, $t6, no_update
	move $t3, $t4

no_update:
	addi $t4, $t4, 1
	j sort_inner

do_swap:
	sll $t5, $t3, 2
	add $t6, $t1, $t5
	lw $t7, 0($t6)

	sll $t5, $t2, 2
	add $t8, $t1, $t5
	lw $t4, 0($t8)

	sw $t4, 0($t6)
	sw $t7, 0($t8)

	addi $t2, $t2, 1
	j sort_outer

sort_done:
	jr $ra
	
	
calcSum:                    # add up top sorted scored (k)
	addi $sp, $sp, -12      # 3 words (4x3)
	sw $ra, 8($sp)          # unique values
	sw $a0, 4($sp)          # ad of array
	sw $a1, 0($sp)          # n of elements

	blez $a1, calc_base     # k</0, 0

	addi $a1, $a1, -1       # k-1
	jal calcSum

	lw $a0, 4($sp)          # resotre a0 and a1
	lw $a1, 0($sp)
	addi $t0, $a1, -1       # index of last element
	sll $t0, $t0, 2         # x4 (byte offset)
	add $t0, $a0, $t0
	lw $t1, 0($t0)          # k1 : array(k-1)
	add $v0, $v0, $t1
	j calc_exit

calc_base:
	move $v0, $zero

calc_exit:
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra
