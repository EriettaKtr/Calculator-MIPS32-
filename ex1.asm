#Erietta Koutrou p3240106


		.text
		.globl __start
__start:

		lb $t0, eqa			# $t0 = '='
		lb $t2, pros		# $t2 = '+'
		lb $t3, afai		# $t3 = '-'
		lb $t4, poll		# $t4 = '*'
		lb $t5, diai		# $t5 = '/'
		lb $t6, modulo		# $t6 = '%'
		lb $t7, N			# $t7 = 'n'
		li $t8, 1           # $t8 = 1 (we will use it like flag,1=first time)

		do_loop:
	        beq $t8, 1, first_number

		print_number_prompt:
			li $v0, 4
			la $a0, prompt      #prints("Number:")
			syscall
			j reads_number1

		first_number:
			li $v0, 4
			la $a0, prompta     #prints("Number:") (without \n)
			syscall
			li $t8, 0
								
		reads_number1:
			li $v0, 5
			syscall
			move $t9, $v0    # $t9 = number1 (result) 

		do_loopa:
			li $v0, 4
			la $a0, promptb #prints("Operator:")
			syscall

			li $v0, 12
			syscall
			move $t1, $v0    # $t1 = operator

			# checks if operator is "="
			beq $t1, $t0, show_result # if ($t1=="=") goto show_result

			# checks if operator is not valid
			bne $t1, $t2, chk_minus	#if ($t1(operator)!=$t2("+"))  goto chk_minus
			j read_num2				#goto read_num2
		chk_minus:
			bne $t1, $t3, chk_mult	#if ($t1!=$t3("-"))  goto chk_mult
			j read_num2				#goto read_num2
		chk_mult:
			bne $t1, $t4, chk_div	#if ($t1!=$t4("*"))  goto chk_div
			j read_num2 			#goto read_num2
		chk_div:
			bne $t1, $t5, chk_mod   #if ($t1!=$t5("/"))  goto chk_mod
			j read_num2 			#goto read_num2
		chk_mod:
			bne $t1, $t6, invalid_op#if ($t1!=$t6("%"))  goto invalid_op
			j read_num2 			#goto read_num2

		invalid_op:     #in case $t1(operator) is ivalid:
			li $v0, 4
			la $a0, msgera #prints("Error! Invalid operator")
			syscall
			j exit   #exit

		# reads the second number
		read_num2:
			li $v0, 4
			la $a0, prompt #prints("Number:")
			syscall

			li $v0, 5
			syscall
			move $t8, $v0 # $t8 = number2

		# checks for possible division with zero
			beqz $t8, check_div_mod   	#if ($t8(number2) == 0) goto check_div_mod
			j do_op                     #goto do_op

		check_div_mod:
			beq $t1, $t5, div_by_zero 	# if ($t1== '/') goto div_by_zero
			beq $t1, $t6, div_by_zero	# if ($t1== '%') goto div_by_zero
			j do_op						# goto do_op

		div_by_zero:
			li $v0, 4
			la $a0, msgerb #prints("Error! Divide by zero")
			syscall
			j exit 		   #exit


		do_op:
			beq $t1, $t2, plus_op  # (if $t1==$t2('+') goto plus_op)
			beq $t1, $t3, minus_op # (if $t1==$t3('-') goto minus_op)
			beq $t1, $t4, mult_op  # (if $t1==$t4('*') goto mult_op)
			beq $t1, $t5, div_op   # (if $t1==$t5('/') goto div_op)
			beq $t1, $t6, mod_op   # (if $t1==$t6('%') goto mod_op)
			j do_loopa

		plus_op:
			add $t9, $t9, $t8   # result = result + number2
			j do_loopa			# goto do_loopa
		minus_op:
			sub $t9, $t9, $t8	# result = result - number2
			j do_loopa			# goto do_loopa
		mult_op:
			mul $t9, $t9, $t8	# result = result * number2
			j do_loopa			# goto do_loopa
		div_op:
			div $t9, $t8		# result = result / number2
			mflo $t9			# $t9= (quotient)
			j do_loopa			# goto do_loopa
		mod_op:
			div $t9, $t8		# result = result % number2
			mfhi $t9            # $t9= (remainder)
			j do_loopa			# goto do_loopa

		show_result:
			li $v0, 4
			la $a0, msgB #prints("The result is ")
			syscall

			li $v0, 1
			move $a0, $t9 #prints result
			syscall       

			li $v0, 4
			la $a0, msgA #prints("Do you want to continue with a new expression? (y/n)")
			syscall

			li $v0, 12
			syscall
			move $t8, $v0 #reads users answer, $t8=(users answer y/n)

			beq $t8, $t7, exit # if $t8 ='n',exit
			j do_loop	       # if $t8!='n',loop   

		exit:
			li $v0, 10   #exit
			syscall


		.data
prompta:  .asciiz "Number:"	
prompt:   .asciiz "\nNumber:" 
promptb:  .asciiz "Operator:"
msgB:     .asciiz "\nThe result is "
msgA:     .asciiz "\nDo you want to continue with a new expression? (y/n)"
msgera:   .asciiz "\nError! Invalid operator"
msgerb:   .asciiz "Error! Divide by zero"
eqa:      .byte '='
pros:     .byte '+'
afai:     .byte '-'
poll:     .byte '*'
diai:     .byte '/'
modulo:   .byte '%'
N:        .byte 'n'
