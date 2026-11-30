.data

    array: .word 94 ,15 ,19 ,107 ,88 ,52 ,46 ,33, 7, 29  
    array_size: .word 10
    msg_antes: .asciiz "Antes:  "
    msg_depois: .asciiz "Depois: "
    msg_am: .asciiz "Antes do merge:  "
    msg_dm: .asciiz "Depois do merge: "
    espaco: .asciiz " "
    nova_linha: .asciiz "\n"

.text
.globl main 
main:
    li $v0, 4                   #imprime "Antes:  "
    la $a0, msg_antes
    syscall
    jal print_array

    la $a0, array               #inicia array
    add $a1, $zero, $zero       #pont esq
    lw $a2, array_size               
    addi $a2, $a2, -1           #pont dir
    jal merge_sort
    
    li $v0, 4                   #imprime "Depois: "
    la $a0, msg_depois
    syscall
    jal print_array

    li $v0, 10                  #termina o programa
    syscall  

merge_sort:

    #b.0 empilha
    addi $sp, $sp, -20
    sw $ra, 16($sp)
    sw $a0, 12($sp)
    sw $a1, 8($sp)
    sw $a2, 4($sp)
    sw $s0, 0($sp)

    #b.1 retorna
    bge $a1,$a2,return

    #b.2 calcula meio
    add $t0, $a1, $a2
    srl $s0, $t0, 1

    #b.3 esq
    move $a2, $s0              #dir vira meio 
    jal merge_sort             #merge_sort(array,esq,meio)

    #b.4 dir
    addi $a1, $s0, 1           #esq=meio+1
    lw $a2, 4($sp)             #restaura dir
    jal merge_sort             #merge_sort(array,meio+1, dir)

    #b.5 chama merge
    li $v0, 4                  #imprime o texto
    la $a0, msg_am
    syscall
    jal     print_array        #vetor antes do merge

    lw $a0, 12($sp)            #restaura o vetor
    lw $a1, 8($sp)             #restaura esq
    move $a2, $s0              #recebe meio
    lw $a3,4($sp)              #recebe dir
    jal merge                  #merge(array,esq,meio,dir)

    li $v0, 4                  #imprime o texto
    la $a0, msg_dm
    syscall
    jal print_array            #vetor depois do merge

    #b.6 restaura
return:
    lw $ra,16($sp)
    lw $a0,12($sp)
    lw $a1,8($sp)
    lw $a2,4($sp)
    lw $s0,0($sp)
    addi $sp, $sp, 20
    jr $ra

merge:
#$a0=vetor $a1=esq $a2=meio $a3=dir
#$t0=i $t1=j $t2=&v[j] $t3=v[j-1] $t4=v[j]

    addi $t0, $a2, 1            #i=meio+1

m_for:
    bgt $t0, $a3, m_fim         #if(i>dir)sai
    move $t1, $t0               #j=i

m_while:
    ble $t1, $a1, m_testa       #if(j<=esq)saidowhile

    sll $t2, $t1, 2             #deslocamento=j*4
    add $t2, $a0, $t2           #$t2=&v[j]
    lw $t3, -4($t2)             #$t3=v[j-1]
    lw $t4,  0($t2)             #$t4=v[j]
    ble $t3, $t4, m_testa       #if(v[j-1]<=v[j])sai

    sw $t4, -4($t2)             #troca os dois
    sw $t3,  0($t2)
    addi $t1, $t1, -1           #j-1
    j m_while

m_testa:
    beq     $t1, $t0, m_fim     #nao se moveu:terminou
    addi    $t0, $t0, 1         #i+1
    j       m_for

m_fim:
    jr      $ra



#imprime o array inteiro 
#$t5= endereco $t6= quantos faltam
print_array:
    la      $t5, array
    lw      $t6, array_size
p_loop:
    beq    $t6, $zero,p_fim
    li      $v0, 1
    lw      $a0, 0($t5)
    syscall
    li      $v0, 4
    la      $a0, espaco
    syscall
    addi    $t5, $t5, 4
    addi    $t6, $t6, -1
    j       p_loop
p_fim:
    li      $v0, 4
    la      $a0, nova_linha
    syscall
    jr      $ra