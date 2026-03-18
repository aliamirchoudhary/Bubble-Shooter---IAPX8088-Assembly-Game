;24L-2558

[org 0x0100]
jmp start

oldisr: dd 0
oldisr_timer: dd 0
pos1: dw 3760
left:   dw  3680
right:  dw  3838
pos2:   dw  0
active: db 0
count: db 0
score: dw 0
bubbleTimer: db 0
gameOver: db 0
bubblesLeft: dw 80
spawnTimer: db 0
randomSeed: dw 0
menuSelection: db 0
gameFlag: db 0


scoreStr: db 'Score: ', 0
gameOverStr: db 'GAME OVER!!!', 0
menuTitle: db 'BUBBLE SHOOTER GAME', 0
playOption: db '1. PLAY GAME!', 0
exitOption: db '2. EXIT!', 0
instructions: db 'Use ARROWS to move, UP to shoot, ESC to exit', 0


fallingBubbles: times 10 dw 0


kbisr:
push ax
push es
mov ax, 0xb800
mov es, ax

in al, 0x60
cmp al, 0x4B
jne nextcmp

mov ax, [pos1]
cmp ax, [left]
jle nomatch

push word [pos1]
call clrbox
sub word [pos1], 2
push word [pos1]
call box

jmp kbend

nextcmp:
cmp al, 0x4D
jne upcmp  

mov ax, [pos1]
cmp ax, [right]
jge nomatch

push word [pos1]
call clrbox
add word [pos1], 2
push word [pos1]
call box

jmp kbend

upcmp:
cmp al, 0x48
jne nomatch

cmp byte [active], 1
    je nomatch  

mov ax, [pos1]
sub ax, 160
mov [pos2], ax

    mov byte [active], 1
    mov byte [count], 0
    call ball
   
    jmp kbend

nomatch:
pop es
pop ax
jmp far [cs:oldisr]

kbend:
mov al, 0x20
out 0x20, al
pop es
pop ax
iret


timerisr:
push ax
push es

cmp byte [cs:gameOver], 1
je timerEnd

inc byte [cs:bubbleTimer]
cmp byte [cs:bubbleTimer], 3
jl checkSpawn
mov byte [cs:bubbleTimer], 0

call moveFallingBubbles

checkSpawn:
inc byte [cs:spawnTimer]
cmp byte [cs:spawnTimer], 20
jl timerEnd
mov byte [cs:spawnTimer], 0

call trySpawnBubble

timerEnd:
mov al, 0x20
out 0x20, al
pop es
pop ax
iret


printstr:
    push bp
    mov bp, sp
    push es
    push ax
    push cx
    push si
    push di

    push ds                
    mov ax, [bp+4]  
    push ax              
    call strlen            
    cmp ax, 0              
    jz exit3                
    mov cx, ax            

    mov ax, 0xb800
    mov es, ax            
    mov al, 80            
    mul byte [bp+8]        
    add ax, [bp+10]        
    shl ax, 1              
    mov di, ax              
    mov si, [bp+4]        
    mov ah, [bp+6]        

    cld                    
nextChar:
    lodsb                  
    stosw                  
    loop nextChar        
 
exit3:
    pop di
    pop si
    pop cx
    pop ax
    pop es
    pop bp
    ret 8


strlen:      
    push bp
    mov bp, sp
    push es
    push cx
    push di

    les di, [bp+4]        
    mov cx, 0xFFFF        
    xor al, al            
    repne scasb            
    mov ax, 0xFFFF        
    sub ax, cx            
    dec ax                

    pop di
    pop cx
    pop es
    pop bp
    ret 4


showMenu:
    pusha
    push es
    
    call clrscr
    
    push 1980
    push 0x0E
    push menuTitle
    call printstrMenu
    
    mov ah, 0x0F
    cmp byte [menuSelection], 0
    jne playNotSelected
    mov ah, 0x0E
playNotSelected:
    push 2280
    push ax
    push playOption
    call printstrMenu
    
    mov ah, 0x0F
    cmp byte [menuSelection], 1
    jne exitNotSelected
    mov ah, 0x0E
exitNotSelected:
    push 2440
    push ax
    push exitOption
    call printstrMenu
    
    push 3080
    push 0x0A
    push instructions
    call printstrMenu
    
    pop es
    popa
    ret

printstrMenu:
    push bp
    mov bp, sp
    push es
    push ax
    push cx
    push si
    push di
    
    mov ax, 0xb800
    mov es, ax
    mov di, [bp+8]
    mov si, [bp+4]
    mov ah, [bp+6]
    
    cld
printLoop:
    lodsb
    cmp al, 0
    je printDone
    stosw
    jmp printLoop
    
printDone:
    pop di
    pop si
    pop cx
    pop ax
    pop es
    pop bp
    ret 6


menu_kbisr:
    push ax
    push es
    
    in al, 0x60
    
    cmp al, 0x48
    je menuUp
    cmp al, 0x50
    je menuDown
    cmp al, 0x1C
    je menuEnter
    cmp al, 0x01
    je menuEsc
    
    jmp menuNomatch

menuUp:
    cmp byte [menuSelection], 0
    je menuNomatch
    dec byte [menuSelection]
    call showMenu
    jmp menuEnd

menuDown:
    cmp byte [menuSelection], 1
    je menuNomatch
    inc byte [menuSelection]
    call showMenu
    jmp menuEnd

menuEnter:
    cmp byte [menuSelection], 0
    je playSelected
    
menuEsc:
    mov ax, 0x4c00
    int 0x21

playSelected:
    mov byte [cs:gameFlag], 1
    jmp menuEnd

menuNomatch:
    pop es
    pop ax
    jmp far [cs:oldisr]

menuEnd:
    mov al, 0x20
    out 0x20, al
    pop es
    pop ax
    iret


initGame:
    call clrscr
    push word [pos1]
    call box
    call bubbles
    
    mov ah, 0x2C
    int 0x21
    mov [randomSeed], dx
    
    mov word [score], 0
    mov word [bubblesLeft], 80
    mov byte [gameOver], 0
    mov byte [active], 0
    mov word [pos2], 0
    mov word [pos1], 3760
    
    mov cx, 10
    mov di, fallingBubbles
    xor ax, ax
    cld
    rep stosw
    
    ret


dispScore:
    pusha
   
    push 65
    push 0
    push 0x0F
    push scoreStr
    call printstr
   
    mov ax, word[score]
    mov bx, 10
    mov cx, 0
   
    cmp ax, 0
    jne toDigits
    mov ax, 0xb800
    mov es, ax
    mov di, 144
    mov word [es:di], 0x0F30
    jmp scoreEnd
   
toDigits:
    xor dx, dx
    div bx
    add dl, '0'
    push dx
    inc cx
    cmp ax, 0
    jne toDigits
   
    mov ax, 0xb800
    mov es, ax
    mov di, 144
        
dispDigits:
    pop dx
    mov dh, 0x0F
    mov [es:di], dx
    add di, 2
    loop dispDigits
   
scoreEnd:
    popa
    ret



moveball:
    pusha
   
    cmp byte [active], 0
    je moveEnd
   
    inc byte [count]
    cmp byte [count], 8
    jl moveEnd
    mov byte [count], 0
   
    call clrball
   
    sub word [pos2], 160
   
    cmp word [pos2], 0
    jl removeBall



    call checkBubbleCollision
    cmp ax, 1
    je handleCollision


    call ball
    jmp moveEnd
   
handleCollision:
    call bubbleCollision
    call ball
    call delay
    call clrball
    mov word [pos2], 0
    mov byte [active], 0
    jmp moveEnd
   
removeBall:
    mov word [pos2], 0
    mov byte [active], 0
   
moveEnd:
    popa
    ret



checkBubbleCollision:
    push es
    push di
    push bx
   
    mov ax, 0xb800
    mov es, ax
    mov di, [pos2]
   
    mov al, [es:di]
    cmp al, 'O'
    jne noCollision
   
    mov bx, 0
checkFalling:
    cmp bx, 20
    je stationaryBubble
    cmp word [fallingBubbles + bx], di
    jne nextFallingCheck
    mov word [fallingBubbles + bx], 0
    jmp bubbleHit
    
nextFallingCheck:
    add bx, 2
    jmp checkFalling
    
stationaryBubble:
    
bubbleHit:
    mov ax, 0x0720
    mov [es:di], ax
    inc word [score]
    dec word [bubblesLeft]
    mov ax, 1
    jmp checkDone
   
noCollision:
    mov ax, 0
   
checkDone:
    pop bx
    pop di
    pop es
    ret



bubbleCollision:
    push es
    push di
    push ax
   
    mov ax, 0xb800
    mov es, ax
    mov di, [pos2]
    mov ax, 0x0720
    mov [es:di], ax
   
    pop ax
    pop di
    pop es
    ret


moveFallingBubbles:
    pusha
    push es
   
    mov ax, 0xb800
    mov es, ax
   
    mov bx, 0
    mov cx, 10
    
moveBubbleLoop:
    mov di, [fallingBubbles + bx]
    cmp di, 0
    je nextBubbleMove
    
    mov ax, 0x0720
    mov [es:di], ax
    
    add di, 160
    
    cmp di, 4000
    jge removeThisBubble
    
    mov ax, [pos1]
    cmp di, ax
    je bubbleHitPlayer
    
    mov al, [es:di]
    cmp al, 'O'
    je removeThisBubble
    
    mov [fallingBubbles + bx], di
    
    mov ax, 0x0300 + 'O'
    mov [es:di], ax
    jmp nextBubbleMove
    
removeThisBubble:
    mov word [fallingBubbles + bx], 0
    dec word [bubblesLeft]
    jmp nextBubbleMove
    
bubbleHitPlayer:
    mov byte [gameOver], 1
    jmp moveEndAll
    
nextBubbleMove:
    add bx, 2
    loop moveBubbleLoop
    
moveEndAll:
    pop es
    popa
    ret

getRandom:
    push bx
    push dx
    
    mov ax, [randomSeed]
    mov bx, 25173
    mul bx
    add ax, 13849
    mov [randomSeed], ax
    
    mov al, ah
    
    pop dx
    pop bx
    ret

trySpawnBubble:
    pusha
    push es
    
    cmp word [bubblesLeft], 0
    jle spawnEnd
    
    mov bx, 0
    mov cx, 10
    
findEmptySlot:
    cmp word [fallingBubbles + bx], 0
    je foundEmpty
    add bx, 2
    loop findEmptySlot
    jmp spawnEnd
    
foundEmpty:
    call getRandom
    and ax, 0x7F
    cmp ax, 80
    jb columnOk
    sub ax, 80
    
columnOk:
    shl ax, 1
    mov di, ax
    
    mov dx, 0xb800
    mov es, dx
    mov dl, [es:di]
    cmp dl, 0x20
    jne spawnEnd
    
    mov [fallingBubbles + bx], di
    
    mov ax, 0x0300 + 'O'
    mov [es:di], ax
    
spawnEnd:
    pop es
    popa
    ret

checkAllBubblesGone:
    cmp word [bubblesLeft], 0
    jg notGoneYet
    
    push es
    push di
    push cx
    
    mov ax, 0xb800
    mov es, ax
    mov di, 0
    mov cx, 2000
    
scanScreen:
    mov al, [es:di]
    cmp al, 'O'
    je bubbleFound
    add di, 2
    loop scanScreen
    
    mov byte [gameOver], 1
    jmp scanDone
    
bubbleFound:
    
scanDone:
    pop cx
    pop di
    pop es
    
notGoneYet:
    ret


showGameOver:
    pusha
    push es
   
    mov ax, 0xb800
    mov es, ax
   
    call clrscr
   
    mov di, 1980
    mov si, gameOverStr
    mov ah, 0x0C
   
gameoverLoop:
    lodsb
    cmp al, 0
    je gameoverDone
    stosw
    jmp gameoverLoop
   
gameoverDone:
    pop es
    popa
    ret

start:
    call showMenu
    
    xor ax, ax
    mov es, ax
    
    mov ax, [es:9*4]
    mov [oldisr], ax
    mov ax, [es:9*4+2]
    mov [oldisr+2], ax
    
    cli
    mov word [es:9*4], menu_kbisr
    mov [es:9*4+2], cs
    sti
    
menuLoop:
    hlt
    
    cmp byte [gameFlag], 1
    je startGameProper
    
    jmp menuLoop

startGameProper:
    mov ax, [oldisr]
    mov bx, [oldisr+2]
    cli
    mov [es:9*4], ax
    mov [es:9*4+2], bx
    sti
    
    call initGame
    
    xor ax, ax
    mov es, ax
    
    mov ax, [es:9*4]
    mov [oldisr], ax
    mov ax, [es:9*4+2]
    mov [oldisr+2], ax
    
    cli
    mov word [es:9*4], kbisr
    mov [es:9*4+2], cs
    sti
    
    mov ax, [es:8*4]
    mov [oldisr_timer], ax
    mov ax, [es:8*4+2]
    mov [oldisr_timer+2], ax
    
    cli
    mov word [es:8*4], timerisr
    mov [es:8*4+2], cs
    sti
    
gameMainLoop:
    cmp byte [gameOver], 1
    je gameOverState
   
    call checkAllBubblesGone
    cmp byte [gameOver], 1
    je gameOverState
   
    call moveball
    call dispScore
    call delay

    mov ah, 1
    int 0x16
    jz gameMainLoop

    mov ah, 0
    int 0x16
    cmp al, 27
    je exitProgram
    jmp gameMainLoop
    
gameOverState:
    call showGameOver
    
    mov ah, 0
    int 0x16
    
    jmp exitProgram

exitProgram:
    mov ax, [oldisr_timer]
    mov bx, [oldisr_timer+2]
    cli
    mov [es:8*4], ax
    mov [es:8*4+2], bx
    sti
    
    mov ax, 0x4c00
    int 0x21

clrscr:
push es
push ax
push cx
push di
mov ax, 0xb800
mov es, ax
xor di, di
mov ax, 0x0720
mov cx, 2000
cld
rep stosw
pop di
pop cx
pop ax
pop es
ret

box:
push bp
mov bp, sp
push es
push ax
push cx
push di

mov ax, 0xb800
mov es, ax
mov di, [bp+4]
mov ah, 65
mov al, " "

mov [es:di], ax

pop di
pop cx
pop ax
pop es
pop bp
ret 2

clrbox:
push bp
mov bp, sp
push es
push ax
push cx
push di

mov ax, 0xb800
mov es, ax  
mov di, [bp+4]
mov ax, 0x0720

mov [es:di], ax

pop di
pop cx
pop ax
pop es
pop bp
ret 2

bubbles:
    push bp
    mov bp, sp
    push es
    push ax
    push cx
    push di
    push bx
    push dx
   
    mov ax, 0xb800
    mov es, ax
    mov cx, 80
   
    mov ah, 0x2C
    int 0x21
    mov ax, dx
   
bubbleLoop:
    push cx
    mov bx, ax
    and bx, 0x7F
    cmp bx, 120
    jb validPos
    sub bx, 120
   
validPos:
    shl bx, 1
    mov di, bx
   
    mov al, [es:di]
    cmp al, 0x20
    jne skipPosition
   
    mov al, 'O'
    mov ah, 0x03
    mov [es:di], ax
   
skipPosition:
    mov ax, bx
    add ax, 13
    and ax, 0xFF
    pop cx
    loop bubbleLoop
   
    pop dx
    pop bx
    pop di
    pop cx
    pop ax
    pop es
    pop bp
    ret

delay:
    push cx
    mov cx, 0x0FFF
l3:
    loop l3
    pop cx
    ret
   
ball:
    push bp
    mov bp, sp
    push es
    push ax
    push di
   
    mov ax, 0xb800
    mov es, ax
    mov di, [pos2]

    mov al, 0xB1
    mov ah, 0x1E
    mov [es:di], ax
   
    pop di
    pop ax
    pop es
    pop bp
    ret
   

clrball:
    push bp
    mov bp, sp
    push es
    push ax
    push di
   
    mov ax, 0xb800
    mov es, ax
    mov di, [pos2]

    mov ax, 0x0720
    mov [es:di], ax
   
    pop di
    pop ax
    pop es
    pop bp
    ret