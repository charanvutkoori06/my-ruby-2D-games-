require 'ruby2d'
set background:'black'

# UI & Start Screen Elements 
set title:"pong - paddle with chris", width:640, height:480
game_started = false
welcomeimage= Image.new('assets/start screen.png', x:240, y:100, width:160, height:150)
title_text = Text.new("pong:with CHRIS", x: 230, y: 240,  size: 30, color: '#EDEAE2')
start_text = Text.new("Press enter Start", x: 230, y:280, size: 20, color: '#EDEAE2')

#button box
btn_x= 220
btn_y= 320
btn_w= 200
btn_h= 45
btn_background= Rectangle.new(x:btn_x, y: btn_y, width: btn_w, height: btn_h, color: '#2E8B57')
btn_text = Text.new("START GAME", x:btn_x + 38, y: btn_y + 11,size: 18 , color: 'white')

# Key listener
 on:key_down do|event|
    if event.key == 'return' && !game_started
        game_started = true
        welcomeimage.remove
        btn_background.remove
        btn_text.remove
        title_text.remove
        start_text.remove
    end
end


#Game Arena Borders
border_top= Rectangle.new(x: 15, y: 15, width: 610, height: 4, color: 'white')
border_bottom= Rectangle.new(x: 15, y: 461, width: 610, height: 4, color: 'white')
border_left=Rectangle.new(x: 15, y: 15, width: 4, height: 450, color: 'white')
border_right=Rectangle.new(x: 621, y: 15, width: 4, height: 450, color: 'white')


# A looping  Audio background track
music = Audio.new('assets/version 1.mp3', loop: true)
music.play

# to start the fucking game 
start_game = lambda do
      unless game_started
        music.stop
        game_started = true
        welcomeimage.remove
        title_text.remove
        btn_background.remove
        btn_text.remove
        start_text.remove
      end
    end

    on:mouse_down do|event|
        if !game_started && event.x >= btn_x && event.x <= (btn_x + btn_w) && event.y && event.y <= (btn_y + btn_h)
            start_game.call
        end
    end

update do
    next unless game_started
    

# A looping background track
music = Audio.new('assets/version 2.mp3', loop: true)
music.play

# Scores
left_score = 0
right_score = 0
left_score_text = Text.new('0', x: 220,y: 30, size: 40, color:'white')
right_score_text = Text.new('0', x: 400,y: 30, size: 40, color:'white')

#Dashed line boy
(25..440).step(27) do |y|
Rectangle.new(x: 318,y: y, width: 4, height: 15, color:'white')
end

# classes

 class Paddle 
    attr_reader :shape

    def initialize(side)
        @directicon = nil
        @width = 50
        @height = 80
        @y= 200
        @speed = 5
        

        if side == :left
            @x =30
            @shape = Image.new('assets/start screen.png', x: @x, y: @y, width: @width, height: @height)
        else
            @x = 560
        @shape = Image.new('assets/right player.png', x: @x, y: @y, width: @width, height: @height)
        end
    end
    def move_up
        if @y > 15 
            @y-= @speed
            @shape.y = @y
        end
    end
    def move_down
        if @y < (Window.height - @height -15)
            @y += @speed
            @shape.y =@y
        end
    end  
    
    def track(traget_y)
         diff = traget_y -@y
    if diff != 0
        movement = diff.abs <@speed ? diff :(diff >0 ? @speed : -@speed)
        @y += movement
        @shape.y =@y
    end
    end

end

# pong ball logic 

class Ball

    attr_reader :shape, :x_velocity
    attr_accessor :x_velocity
    def initialize
        @x =320
        @y =240
        @y_velocity = 4
        @x_velocity = -4
        @shape = Text.new('😊', x: @x, y: @y,size:25 , font: 'c:/windows/fonts/seguiemj.ttf')
    end

    def move (left_paddle, right_paddle)
        if hit_top? || hit_bottom?
        @y_velocity = -@y_velocity
        end
          if collides_with?(left_paddle) && @x_velocity < 0
            @x_velocity = -@x_velocity
            @x = left_paddle.shape.x + left_paddle.shape.width

            # An array of emojis to cycle throught out 
            interactive_emojis=['😁', '🤣', '😂', '😒', '😘', '😉', '😎', '🤩', '🙂', '🤗', '🤔', '😐', '😐', '🤨', '👿', '🤫', '🤡']
            @shape.remove
            @shape = Text.new(interactive_emojis.sample,x: @x, y: @y,size:25 , font: 'c:/windows/fonts/seguiemj.ttf')
        
          elsif collides_with?(right_paddle) && @x_velocity > 0
            @x_velocity = -@x_velocity
            @x = right_paddle.shape.x - 25
            interactive_emojis=['😁', '🤣',  '😂', '😒', '😘', '😉', '😎', '🤩', '🙂', '🤗', '🤔', '😐', '😐', '🤨', '👿', '🤫', '🤡']
            @shape.remove
           @shape = Text.new(interactive_emojis.sample,x: @x, y: @y,size:25 , font: 'c:/windows/fonts/seguiemj.ttf')
          end    
        @x = @x + @x_velocity
        @y = @y + @y_velocity

        if @x < 0 || @x > 640
            @x = 320
            @y = 240
            @x_velocity = -@x_velocity
        end

        @shape.x = @x
        @shape.y =@y
    end

# hit box logic

    private

   def hit_top?
    @y  <= 19
   end
     def hit_bottom?
        @y >= 436
     end
  

    def  collides_with?(paddle)
        @shape.x < paddle.shape.x + paddle.shape.width &&
        @shape.x + @shape.width > paddle.shape.x && 
      @shape.y < paddle.shape .y + paddle.shape.height &&
       @shape.y + @shape.height > paddle.shape.y
    end
end

ball = Ball.new
left_player = Paddle.new(:left)
right_player = Paddle.new(:right)

update do
 ball.move(left_player, right_player)
  if ball.x_velocity > 0
    right_player.track(ball.shape.y)
    else
        idle_y = 200 + (Math.sin(Time.now.to_f * 3) * 60).to_i
        right_player.track(idle_y)
         if game_started
            if ball.shape.x < 0
                right_score += 1
                right_score_text.text = right_score.to_s
                ball.reset
            end
        end
    end
    if ball.shape.x <= 15
        right_score += 1
        right_score_text.remove
        right_score_text =Text.new(right_score.to_s, x: 400, y: 30, size: 40, color:'white', font: 'c:/Windows/fonts/seguiemj.ttf')
        ball.instance_variable_set(:@x, 320)
        ball.instance_variable_set(:@y, 240)
        ball.shape.x = 320
        ball.shape.y =240
        ball.x_velocity =-ball.x_velocity
      elsif ball.shape.x >= 615
        left_score += 1
        left_score_text.remove
        left_score_text =Text.new(left_score.to_s, x: 220, y: 30, size: 40, color:'white', font: 'c:/Windows/fonts/seguiemj.ttf')
        ball.instance_variable_set(:@x, 320)
        ball.instance_variable_set(:@y, 240)
        ball.shape.x =320
        ball.shape.y =240
        ball.x_velocity =-ball.x_velocity
      
    end    
end

#Key listeners
on :key_held do |event|
    if event.key == 'up'
        
        left_player.move_up
    elsif event.key == 'down'
        left_player.move_down
    end
end

end

show