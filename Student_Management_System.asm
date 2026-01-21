/**************************************************************************************************\
 * Project Title : Student Management System (Assembly / COAL Based)                               *
 * Course/Domain : Computer Organization and Assembly Language (COAL)                              *
 * Description   : This project implements a Student Management System using assembly language     *
 *                 concepts. It integrates core COAL principles such as memory management,         *
 *                 registers, and low-level file handling to provide functionalities for student    *
 *                 registration, record management, and reporting.                                 *
 *                                                                                                 *
 * Developed By  : Muhammad Habib (SAP ID: 62669)                                                  *
 *                                                                                                 *
 * Purpose       : Created as an academic project to demonstrate practical applications of         *
 *                 computer organization and assembly language concepts in building efficient,     *
 *                 low-level management systems. This header serves as a professional record of    *
 *                 authorship for future reference.                                                *
 *                                                                                                 *
 * Instructor    : Sir Syed Hassaan Ali Shah                                                            *
 \**************************************************************************************************/



.MODEL SMALL
.STACK 100H
.DATA
menu db 13,10, '+----------------------------------------------+',13,10
     db '�         STUDENT MANAGEMENT SYSTEM           �',13,10
     db '�---------------------------------------------�',13,10
     db '� 1. Add Student                              �',13,10
     db '� 2. Search Student by ID                     �',13,10
     db '� 3. Update Student                           �',13,10
     db '� 4. Delete Student                           �',13,10
     db '� 5. Exit                                     �',13,10
     db '+----------------------------------------------+',13,10
     db 'Enter choice: $'

newline db 13,10,'$'
max db 10
count db 0

ids db 10 dup(0)
names db 10*20 dup('$')
ages db 10 dup(0)

msg_id db 'Enter ID (0-255): $'
msg_name db 'Enter Name: $'
msg_age db 'Enter Age: $'
msg_found db 'Student Found:',13,10,'$'
msg_nf db 'Student Not Found!',13,10,'$'
msg_update db 'Enter new Age: $'
msg_upd_name db 'Enter new Name: $'
msg_deleted db 'Student Deleted.',13,10,'$'
msg_nostu db 'No student added yet!',13,10,'$'

tempName db 20 dup('$')
buffer db 5 dup(0)

.CODE

main:
    mov ax, @data  ; this will load data segment 
    mov ds, ax
                   ; this will set ds register 
menu_loop:
    lea dx, menu      ; this loads menu text
    call printstr     ; this shows our menu
    call read_char    ; thhis gets user input 

    cmp al, '1'       ; check if input is 1
    je add_student    ; if yes then jump to add student 
    cmp al, '2'       ; check if input is 2
    je search_student   ; jump to search student 
    cmp al, '3'        ; check if input is 3
    je update_student   ; jump to update student 
    cmp al, '4'         ;check if input is 4
    je delete_student    ; jump to delete student 
    cmp al, '5'         ;check if input is 5
    je exit              ; this exits the program 

    jmp menu_loop         ; this repeats the menu 

; ------------ Add Student ------------------

add_student:
    mov al, count
    cmp al, max
    jae menu_loop

    call newlinep
    lea dx, msg_id
    call printstr
    call read_number
    mov bl, al
    mov al, count
    mov ah, 0
    mov si, ax
    mov [ids + si], bl

    call newlinep
    lea dx, msg_name
    call printstr
    lea di, tempName
    call read_string

    mov al, count
    mov ah, 0
    mov si, ax
    mov ax, 20
    mul si
    lea di, names
    add di, ax
    lea si, tempName
    mov cx, 20
    rep movsb

    call newlinep
    lea dx, msg_age
    call printstr
    call read_number
    mov bl, al
    mov al, count
    mov ah, 0
    mov si, ax
    mov [ages + si], bl

    inc count
    jmp menu_loop

; ------------ Search Student ------------------

search_student:
    call newlinep
    lea dx, msg_id
    call printstr
    call read_number
    mov bl, al
    mov si, 0

search_loop:
    mov al, count
    mov ah, 0
    cmp si, ax
    jae not_found
    mov al, [ids + si]
    cmp al, bl
    je found
    inc si
    jmp search_loop

found:
    call newlinep
    lea dx, msg_found
    call printstr
    call newlinep
    mov al, [ids + si]
    call print_number
    call newlinep

    mov ax, 20
    mul si
    lea di, names
    add di, ax

print_name_found:
    mov al, [di]
    cmp al, '$'
    je name_found_end
    mov ah, 02h
    mov dl, al
    int 21h
    inc di
    jmp print_name_found

name_found_end:
    call newlinep
    mov al, [ages + si]
    call print_number
    call newlinep
    jmp menu_loop

not_found:
    call newlinep
    lea dx, msg_nf
    call printstr
    jmp menu_loop

; ------------ Update Student ------------------

update_student:
    call newlinep
    lea dx, msg_id
    call printstr
    call read_number
    mov bl, al
    mov si, 0

update_loop:
    mov al, count
    mov ah, 0
    cmp si, ax
    jae not_found_update
    mov al, [ids + si]
    cmp al, bl
    je update_found
    inc si
    jmp update_loop

update_found:
    call newlinep
    lea dx, msg_update
    call printstr
    call read_number
    mov [ages + si], al

    call newlinep
    lea dx, msg_upd_name
    call printstr
    lea di, tempName
    call read_string

    mov ax, 20
    mul si
    lea di, names
    add di, ax
    lea si, tempName
    mov cx, 20
    rep movsb

    jmp menu_loop

not_found_update:
    call newlinep
    lea dx, msg_nf
    call printstr
    jmp menu_loop

; ------------ Delete Student ------------------

delete_student:
    call newlinep
    lea dx, msg_id
    call printstr
    call read_number
    mov bl, al
    mov si, 0

delete_loop:
    mov al, count
    mov ah, 0
    cmp si, ax
    jae not_found_delete
    mov al, [ids + si]
    cmp al, bl
    je delete_found
    inc si
    jmp delete_loop

delete_found:
    mov al, count
    mov ah, 0
    mov cx, ax
    dec cx
    mov di, si

shift_loop:
    cmp di, cx
    jae finish_delete

    mov al, [ids + di + 1]
    mov [ids + di], al

    mov al, [ages + di + 1]
    mov [ages + di], al

    mov bx, di
    mov ax, 20
    mul bx
    lea si, names
    add si, ax

    mov bx, di
    inc bx
    mov ax, 20
    mul bx
    lea di, names
    add di, ax

    mov cx, 20
    rep movsb

    inc di
    inc si
    jmp shift_loop

finish_delete:
    dec count
    call newlinep
    lea dx, msg_deleted
    call printstr
    jmp menu_loop

not_found_delete:
    call newlinep
    lea dx, msg_nf
    call printstr
    jmp menu_loop

; ------------ Exit ------------------

exit:
    mov ah, 4ch
    int 21h

; ------------ Utility Procedures ------------------

printstr:
    mov ah, 09h
    int 21h
    ret

read_char:
    mov ah, 01h
    int 21h
    ret

read_string:
    mov cx, 20
    mov si, di
.read_loop:
    call read_char
    cmp al, 13
    je .done
    mov [si], al
    inc si
    loop .read_loop
.done:
    mov [si], '$'
    ret

read_number:
    xor ax, ax
    xor bx, bx
    mov cx, 3
.read_num_loop:
    call read_char
    cmp al, 13
    je .end_read
    cmp al, '0'
    jb .invalid
    cmp al, '9'
    ja .invalid
    sub al, '0'
    mov ah, 0
    mov dx, 10
    mul dx
    add ax, bx
    mov bx, ax
    loop .read_num_loop
.end_read:
    mov al, bl
    ret
.invalid:
    mov al, 0
    ret

print_number:
    push ax
    push bx
    push cx
    push dx
    mov ah, 0
    mov bl, 10
    xor cx, cx
.next:
    xor dx, dx
    div bl
    push dx
    inc cx
    test ax, ax
    jnz .next
.print:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop .print
    pop dx
    pop cx
    pop bx
    pop ax
    ret

newlinep:
    lea dx, newline
    call printstr
    ret

END