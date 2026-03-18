# 🎯 Bubble Shooter Game - IApx8088 Assembly

A classic arcade-style bubble shooter game built entirely in 16-bit assembly language for the IApx8088 processor. This game demonstrates low-level programming concepts including interrupt handling, real-time animation, and memory-mapped graphics.

## 📋 Game Overview

**Bubble Shooter** is a terminal-based game where the player controls a shooter at the bottom of the screen to pop falling bubbles. The game features a fully interactive menu system, real-time score tracking, and progressively challenging gameplay with up to 10 bubbles falling simultaneously.



## ✨ Key Features

### 🎮 Core Gameplay

* **Smooth Controls**: Left/Right arrow keys to move shooter, Up arrow to shoot
* **Dynamic Bubble Generation**: Bubbles spawn randomly from the top
* **Multi-Bubble System**: Up to 10 bubbles can fall at the same time
* **Score Tracking**: Real-time score display at top-left corner
* **Game Over Detection**: Ends when all 80 initial bubbles are popped



### 🖥️ Technical Highlights

* **Interrupt-Driven**: Uses INT 09h (keyboard) and INT 08h (timer) handlers
* **Real-Time Animation**: Timer-based bubble movement at \~0.16s intervals
* **Random Generation**: Pseudo-random number generator for bubble positions
* **Video Memory**: Direct manipulation of 0xB800 text-mode buffer
* **State Management**: Separate menu and game states with smooth transitions



## 🎯 Game Components

### 1\. **Menu System**

* Interactive menu with "PLAY GAME!" and "EXIT!" options
* Visual feedback with yellow highlighting for selected option
* Green instructional text at bottom
* UP/DOWN navigation, ENTER to select, ESC to exit

### 2\. **Shooter Controls**

* **Initial Position**: Bottom row (row 23), centered at column 40
* **Movement Range**: Columns 0-79 (3680-3838 in video memory)
* **Projectile**: Single bubble shot upward with visual feedback

### 3\. **Bubble Mechanics**

* **Stationary Bubbles**: 80 initial bubbles randomly placed in upper rows
* **Falling Bubbles**: Up to 10 active falling bubbles at once
* **Movement Speed**: Moves down 1 row every \~0.16 seconds (3 timer ticks)
* **Spawning Rate**: New bubble attempts every \~1 second (20 timer ticks)
* **Random Columns**: Each bubble spawns at a unique random column (0-79)

### 4\. **Collision System**

* **Bubble Hit**: Shot colliding with any 'O' increments score and removes bubble
* **Player Collision**: Falling bubble hitting shooter ends game
* **Bubble Stacking**: Falling bubble hitting stationary bubble disappears
* **Bottom Removal**: Bubbles reaching bottom are removed from play

### 5\. **Score Display**

* Located at top-left corner (row 0, column 65)
* Updates in real-time
* Shows "Score: X" with current points
* Each popped bubble = 1 point

## 🛠️ Technical Architecture

### Data Structures

```assembly
fallingBubbles: times 10 dw 0    ; Array of active falling bubble positions
bubblesLeft: dw 80                ; Remaining bubbles counter
score: dw 0                       ; Player's current score
gameOver: db 0                     ; Game state flag (0=active, 1=game over)
gameFlag: db 0                     ; Menu-to-game transition flag
```



### Interrupt Handlers

1. **`kbisr`** - Game keyboard handler

   * Left/Right arrow: Move shooter
   * Up arrow: Shoot projectile
   * ESC: Exit game
2. **`menu\_kbisr`** - Menu keyboard handler

   * Up/Down: Navigate options
   * Enter: Select option
   * ESC: Exit program
3. **`timerisr`** - Timer interrupt

   * Moves all falling bubbles
   * Spawns new bubbles
   * Runs every 18.2 times/second



### Key Functions

|Function|Purpose|
|-|-|
|`moveFallingBubbles`|Updates positions of all active bubbles|
|`trySpawnBubble`|Attempts to generate new random bubble|
|`checkBubbleCollision`|Detects projectile hits|
|`getRandom`|Generates pseudo-random numbers|
|`checkAllBubblesGone`|Verifies if game should end|
|`dispScore`|Renders score on screen|
|`showMenu`|Displays interactive menu|

## 

## 🎨 Visual Design

* **Bubbles**: Green 'O' characters (0x03 attribute)
* **Shooter**: Light blue block character (0xB1 with 0x1E attribute)
* **Menu Title**: Yellow text (0x0E attribute)
* **Menu Options**: White text, yellow when selected
* **Instructions**: Light green text (0x0A attribute)
* **Score**: White text (0x0F attribute)
* **Game Over**: Red text (0x0C attribute)



## 🚀 Getting Started

### Prerequisites

* DOSBox or compatible 8086 emulator
* NASM assembler



### Installation

1. Save the code as `BubbleShooter.asm`
2. Assemble: `nasm BubbleShooter.asm -o BubbleShooter.com`
3. Run in DOSBox: `BubbleShooter.com`



### Gameplay Instructions

1. From menu, use UP/DOWN to select "PLAY GAME!"
2. Press ENTER to start
3. Control shooter with LEFT/RIGHT arrows
4. Press UP to shoot
5. Pop all 80 bubbles to win
6. Press ESC anytime to exit



## 📚 Educational Value

This game demonstrates essential assembly language concepts:

* **Real-mode programming** for IApx8088
* **Interrupt Service Routines** (ISRs) for keyboard and timer
* **Video memory mapping** at 0xB800
* **Random number generation** using LCG algorithm
* **State machines** for game flow
* **Array manipulation** for multiple objects
* **Collision detection** algorithms
* **Timer-based animation** without frame drops



## 🔧 Customization Options

You can modify:

* `bubblesLeft` - Change initial bubble count
* Timer values in `timerisr` - Adjust game speed
* `fallingBubbles` array size - Change maximum simultaneous bubbles
* Color attributes - Customize visual appearance
* Shooter movement bounds - Adjust play area



## 🎓 Academic Context

Developed for the "Assembly Language Programming" course using Bilal Hashmi's textbook. Demonstrates practical application of:

* Chapter 7: Keyboard and Mouse Interrupts
* Chapter 8: Timer Interrupts and Multitasking
* Chapter 9: Video Graphics
* Chapter 10: Random Number Generation



## 👨‍💻 Author

**Muhammad Ali Aamir**



## 📄 License

This project is open-source and available for educational purposes.

\---

*Experience the nostalgia of classic arcade gaming through the lens of low-level assembly programming!*

