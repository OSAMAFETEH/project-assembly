
.model small 

.stack 100h  

.data     

  
    prompt      db 'Enter a single word (max 50 chars) and press Enter:$'
    msg_ok      db 13,10,'Correct spelling.$'
    msg_notfound db 13,10,'Word not found. Suggestions:$'
    crlf        db 13,10,'$'
    max_input   equ 50 
    

    inbuf_max   db max_input
    inbuf_cnt   db 0
    inbuf       db max_input dup(0)

    
    dict_start  db 'HELLO',0,'HELP',0,'HALL',0,'WORLD',0,'ASSEMBLY',0,'COMPUTER',0,'COMPILER',0,'PROGRAM',0,'PROG',0,0

    
    temp_word   db 50 dup(0)
    user_word   db 50 dup(0) 

.code
start:
    mov ax, @data
    mov ds, ax
    mov es, ax     

main_loop:
   
    mov dx, offset prompt
    mov ah, 09h
    int 21h

   
    mov dx, offset inbuf_max
    mov ah, 0Ah
    int 21h

    
    mov dx, offset crlf
    mov ah, 09h
    int 21h

    
    mov cl, inbuf_cnt
    cmp cl, 0
    je main_loop    
    mov si, offset inbuf
    mov di, offset user_word
    mov ch, 0       
copy_upper:
    lodsb          
    cmp al, 'a'
    jb not_lower
    cmp al, 'z'
    ja not_lower
    sub al, 20h    
not_lower:
    stosb          
    loop copy_upper
    
    
    mov byte ptr [di], 0

   
    mov si, offset dict_start
    mov bx, 0       

search_dict:
    cmp byte ptr [si], 0    
    je not_found

    
    mov di, offset user_word
    call compare_strings
    jc found_word   

   
next_word:
    cmp byte ptr [si], 0
    je next_word_end
    inc si
    jmp next_word
next_word_end:
    inc si
    jmp search_dict

found_word:
    
    mov dx, offset msg_ok
    mov ah, 09h
    int 21h
    jmp continue_loop

not_found:
    
    mov dx, offset msg_notfound
    mov ah, 09h
    int 21h
    
    mov dx, offset crlf
    mov ah, 09h
    int 21h
    
    
    mov si, offset dict_start
    mov cx, 0      

find_suggestions:
    cmp byte ptr [si], 0    
    je end_suggestions
    
    
    mov al, [si]
    cmp al, [user_word]
    jne skip_suggestion
    
    mov al, [si+1]
    cmp al, [user_word+1]
    jne skip_suggestion
    
    
    call print_dict_word
    mov dx, offset crlf
    mov ah, 09h
    int 21h
    
    inc cx
    cmp cx, 5       
    jae end_suggestions

skip_suggestion:
    
    call skip_to_next_word
    jmp find_suggestions

end_suggestions:
    cmp cx, 0
    jne continue_loop
    
    mov dx, offset crlf
    mov ah, 09h
    int 21h

continue_loop:
    
    mov dx, offset crlf
    mov ah, 09h
    int 21h
    
    mov ah, 08h    
    int 21h
    
    jmp main_loop

; -----------------------------------


compare_strings proc
    push si
    push di
    push ax
compare_loop:
    mov al, [si]
    mov ah, [di]
    cmp al, ah
    jne not_equal
    cmp al, 0       
    je equal
    inc si
    inc di
    jmp compare_loop
equal:
    stc             
    jmp compare_done
not_equal:
    clc             
compare_done:
    pop ax
    pop di
    pop si
    ret
compare_strings endp


print_dict_word proc
    push ax
    push dx
    push si
print_loop:
    mov al, [si]
    cmp al, 0
    je print_done
    mov dl, al
    mov ah, 02h
    int 21h
    inc si
    jmp print_loop
print_done:
    pop si
    pop dx
    pop ax
    ret
print_dict_word endp


skip_to_next_word proc
skip_loop:
    cmp byte ptr [si], 0
    je skip_done
    inc si
    jmp skip_loop
skip_done:
    inc si
    ret
skip_to_next_word endp

end start