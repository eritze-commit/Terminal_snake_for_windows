package main
import "core:fmt"
import "core:time"
import "core:math/rand"
import "core:sys/windows"
X_arena_size : int : 20
Y_arena_size : int : 10

frame_buffer : [Y_arena_size][X_arena_size]int 
input_state : u8 = 0
// game_speed : int = 64
alive : bool = true 
apple_spawned : bool = false
vec2 :: struct {
    x : int,
    y : int,
    
}
snake_body : [dynamic]vec2




rand_range :: proc(min : int , max : int  ) -> int {
    return rand.int_range(min,max) }
generate_apple :: proc() {
    apple_x  : int
    apple_y : int 
    for  {
        apple_x  =  rand_range(2,len(frame_buffer[0])-2) 
        apple_y = rand_range(2,len(frame_buffer)-2) 
        if frame_buffer[apple_y][apple_x] == 0 {
            break
            
        } 
    
    }
    frame_buffer[apple_y][apple_x] = 1
    apple_spawned = true 
    
}
snake_movement :: proc( ) {
    snake_end : ^vec2 = &snake_body[0]
    snake_head : ^vec2 = &snake_body[len(snake_body)-1]
    direction : vec2
    current_tail : vec2
    remove_tail : bool = true 
    cur_head : vec2 
    switch input_state {
        case 0 : 
            direction.x = 1
            direction.y = 0
        case 1 : 
            direction.x = -1
            direction.y = 0
        case 2 : 
            direction.x = 0
            direction.y = -1 
        case 3 : 
            direction.x = 0 
            direction.y = 1 
    }           
                current_tail.y , current_tail.x = snake_end^.y,  snake_end^.x
                //frame_buffer[current_tail.y][current_tail.x] = 0  
                frame_buffer[snake_end^.y][snake_end^.x] = 0 
                //frame_buffer[snake_end^.y][snake_end^.x] = 0
                snake_end^.x , snake_end^.y = snake_head^.x + direction.x , snake_head^.y + direction.y
               
                //
                if snake_end^.x >=  X_arena_size { 
                    snake_end^.x = 1
                } if snake_end^.x <= 0 {
                    snake_end^.x = X_arena_size - 1
                }  if snake_end^.y <= 0 {
                    snake_end^.y =  Y_arena_size  - 1 
                }  if snake_end^.y >= Y_arena_size {
                    snake_end^.y = 0 
                }
                if frame_buffer[snake_end^.y][snake_end^.x] == 2 {
                    alive = false 
                } 

                if frame_buffer[snake_end^.y][snake_end^.x] == 1 {
                   // frame_buffer[snake_end^.y][snake_end^.x] = 2
                    remove_tail = false 
                    apple_spawned = false 
                } else
                {
                     frame_buffer[current_tail.y][current_tail.x] = 0
                }
                
                frame_buffer[snake_end^.y][snake_end^.x] = 2
                cur_head.x , cur_head.y = snake_end^.x , snake_end^.y ;
                append(&snake_body,vec2{x = cur_head.x, y = cur_head.y})
                
                fmt.printf("x - %d, y - %d , Lenght - %d \n",cur_head.x, cur_head.y , len(snake_body)-1)

               // frame_buffer[cur_head.y][cur_head.x] = 2
                if remove_tail == true {
                    ordered_remove(&snake_body, 0)
                } else {
                     //frame_buffer[cur_head.y][cur_head.x] = 2
                }
                
           
                    

}
input_handling :: proc() {
    if windows.GetAsyncKeyState(windows.VK_A) & 0x7FFF != 0 {
        input_state = 1
    } else if windows.GetAsyncKeyState(windows.VK_D) & 0x7FFF != 0 {
        input_state = 0
    } else if windows.GetAsyncKeyState(windows.VK_W) & 0x7FFF != 0 {
        input_state = 2
    } else if windows.GetAsyncKeyState(windows.VK_S) & 0x7FFF != 0 {
        input_state = 3
    }
}
update :: proc() {
    if apple_spawned  == false {
        generate_apple()
    }
    snake_movement()
}

 //render operation
render :: proc() {
    for y in 0..<len(frame_buffer) {
        for x in 0..<len(frame_buffer[0]) {
            char : string
            switch frame_buffer[y][x] {
                case 0:
                    char = "." 
                case 1:
                    char = "@"
                case 2:
                    char = "#"
            }
            fmt.printf("\x1b[%d;%dH%s",y,x,char)
            //fmt.printf(" x = %d, y = %d ",x,y)
        }
    }
}


main :: proc() {
    //fmt.print("-TERMINAL---SNAKE-\n")
    fmt.print("\x1b[?25l")
    fmt.print("\x1b[2J")
    fmt.printf("%d , %d",len(frame_buffer), len(frame_buffer[0]))
    append(&snake_body,vec2{x = 1, y = 1})
    //frame_buffer[rand_range(5,15)][rand_range(15,45)] = 1
    //update loop
    for alive {
        input_handling()
        update()
        fmt.print("render\n")
        render()
        time.sleep(128  * time.Millisecond)
    }
}
