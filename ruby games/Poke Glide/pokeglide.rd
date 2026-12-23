require 'ruby2d'

set background: 'blue'
set width: 1080
set height: 780

FONT_PATH = 'floppy brid/fonts/pixel/PixelOperatorHBSC.ttf'

# parallax layers
# far background
bg1 = Image.new('floppy brid/assets/background.png', x: 0, y: 0, z: 0)
bg2 = Image.new('floppy brid/assets/background.png', x: bg1.width, y: 0, z: 0)

# mid ground layer
mid_bg1 = Image.new('floppy brid/assets/layer-1.png', x: 0, y: 360, z: 1)
mid_bg2 = Image.new('floppy brid/assets/layer-1.png', x: mid_bg1.width, y: 360, z: 1)

# ground layer
GROUND_Y = 660
GROUND_H = 780 - GROUND_Y
ground1 = Image.new('floppy brid/assets/layer-2.png', x: 0, y: GROUND_Y, width: 1080, height: GROUND_H, z: 2)
ground2 = Image.new('floppy brid/assets/layer-2.png', x: 1080, y: GROUND_Y, width: 1080, height: GROUND_H, z: 2)

state = :menu
# A looping  Audio background track
music = Audio.new('floppy brid/assets/bg_music.mp3', loop: true)
music.play

#load the hop sound effect (using .wav)
hop_sound = Audio.new('floppy brid/assets/hop_sound-effect.wav')

# Start screen UI (1080x780 centered)
title_text = Text.new(
  'POKE GLIDE',
  x: 330,
  y: 190,
  size: 64,
  color: 'yellow',
  z: 20,
  font: FONT_PATH
)
prompt_text = Text.new(
  'Press SPACE / ENTER or click START',
  x: 325,
  y: 285,
  size: 24,
  color: 'white',
  z: 20,
  font: FONT_PATH
)
btn_box = Rectangle.new(
  x: 440,
  y: 350,
  width: 200,
  height: 64,
  color: '#2b6cb0',
  z: 20
)
btn_label = Text.new(
  'START',
  x: 492,
  y: 365,
  size: 30,
  color: 'white',
  z: 21,
  font: FONT_PATH
)

# Gameplay objects
pokemon = Image.new('floppy brid/assets/hero2.png', x: 250, y: 300, z: 5, width: 160, height: 160)
pokemon.remove

total_score = 0

score_text = Text.new(
  'Score: 0',
  x: 250,
  y: 30,
  size: 50,
  color: 'yellow',
  z: 10,
  font: FONT_PATH
)
score_text.remove

pillars = []

def spawn_pair(x, pillars)
  gap_y = rand(250..380)
  gap_size = 130

  top_y = gap_y - 650
  bottom_y = gap_y + gap_size

  top = Image.new(
    'floppy brid/assets/pillar01.png',
    x: x,
    y: top_y,
    z: 3,
    width: 650,
    height: 650
  )

  bottom = Image.new(
    'floppy brid/assets/pillar02.png',
    x: x,
    y: bottom_y,
    z: 3,
    width: 650,
    height: 650
  )

  pillars << [top, bottom, false]
end

spawn_timer = 0
bg_speed = 1
mid_speed = 2
ground_speed = 4
pillar_speed = 5
difficulty_timer = 0
velocity = 0
gravity = 0.5

reset_and_start = lambda do
  return unless state == :menu

  state = :playing

  # Clear any leftover pillars
  pillars.each do |pair|
    pair[0].remove
    pair[1].remove
  end
  pillars.clear

  # Reset counters and physics
  total_score = 0
  spawn_timer = 0
  difficulty_timer = 0
  pillar_speed = 5
  velocity = -8

  pokemon.x = 250
  pokemon.y = 300

  score_text.remove
  score_text = Text.new(
    'Score: 0',
    x: 250,
    y: 30,
    size: 50,
    color: 'yellow',
    z: 10,
    font: FONT_PATH
  )

  spawn_pair(1000, pillars)
  spawn_pair(1600, pillars)
  spawn_pair(2000, pillars)
  spawn_pair(2500, pillars)

  [title_text, prompt_text, btn_box, btn_label].each(&:remove)
  Window.add(pokemon)
  Window.add(score_text)
end

return_to_menu = lambda do
  return unless state == :playing

  state = :menu
  velocity = 0

  pillars.each do |pair|
    pair[0].remove
    pair[1].remove
  end
  pillars.clear

  pokemon.remove
  score_text.remove

  [title_text, prompt_text, btn_box, btn_label].each { |obj| Window.add(obj) }
end

update do
  # Parallax layers keep scrolling smoothly in both states
  bg1.x -= bg_speed
  bg2.x -= bg_speed
  bg1.x = bg2.x + bg2.width if bg1.x <= -bg1.width
  bg2.x = bg1.x + bg1.width if bg2.x <= -bg2.width

  # mid background
  mid_bg1.x -= mid_speed
  mid_bg2.x -= mid_speed
  mid_bg1.x = mid_bg2.x + mid_bg2.width if mid_bg1.x <= -mid_bg1.width
  mid_bg2.x = mid_bg1.x + mid_bg1.width if mid_bg2.x <= -mid_bg2.width

  # ground
  ground1.x -= ground_speed
  ground2.x -= ground_speed
  ground1.x = ground2.x + ground2.width if ground1.x <= -ground1.width
  ground2.x = ground1.x + ground1.width if ground2.x <= -ground1.width

  if state == :menu
    prompt_text.y = 285 + Math.sin(Time.now.to_f * 4) * 5
    next
  end

  pillars.each do |pair|
    top = pair[0]
    bottom = pair[1]
    passed = pair[2]

    top.x -= pillar_speed
    bottom.x -= pillar_speed

    # Player hitbox
     pad_left = 42
    pad_right = 42
    pad_top = 48
    pad_bottom = 84

  pokemon_left   = pokemon.x + pad_left
  pokemon_right  = pokemon_left + pokemon.width - pad_right
  pokemon_top    = pokemon.y + pad_top
  pokemon_bottom = pokemon_top + pokemon.height - pad_bottom

    # Top pillar hitbox
    top_left   = top.x + 250
    top_right  = top_left + 130

    top_top    = top.y + 31
    top_bottom = top_top + (top.height - 100)

    # Bottom pillar hitbox
    bottom_left   = bottom.x + 250
    bottom_right  = bottom_left + 130

    bottom_top    = bottom.y + 80
    bottom_bottom = bottom_top + (bottom.height - 100)

    # Top collision
    if pokemon_left < top_right &&
       pokemon_right > top_left &&
       pokemon_top < top_bottom &&
       pokemon_bottom > top_top

      
      return_to_menu.call
      break
    end

    # Bottom collision
    if pokemon_left < bottom_right &&
       pokemon_right > bottom_left &&
       pokemon_top < bottom_bottom &&
       pokemon_bottom > bottom_top

      
      return_to_menu.call
      break
    end

    if !passed && top_right < pokemon.x
      puts 'POINT!'

      total_score += 1

      score_text.remove

      score_text = Text.new(
        "Score: #{total_score}",
        x: 250,
        y: 30,
        size: 50,
        color: 'yellow',
        z: 10,
        font: FONT_PATH
      )

      pair[2] = true
    end
  end

  next unless state == :playing

  # remove old pillars
  pillars.reject! do |pair|
    if pair[0].x < -700
      pair[0].remove
      pair[1].remove
      true
    else
      false
    end
  end

  # respawn timer
  spawn_timer += 1
  if spawn_timer >= 100
    last_x = pillars.empty? ? 1080 : pillars.last[0].x
    spawn_pair([last_x + 500, 1180].max, pillars)
    spawn_timer = 0
  end

  # Gradually increase difficulty
  difficulty_timer += 1
  if difficulty_timer >= 600
    pillar_speed += 1
    difficulty_timer = 0
  end

  # Gravity and vertical movement
  velocity += gravity
  pokemon.y += velocity

  # prevent flying off the top screen
  if pokemon.y < 0
    pokemon.y = 0
    velocity = 0
  end

  # ground collision
  if pokemon.y + pokemon.height >= 700

    return_to_menu.call
  end
end

on :key_down do |event|
  if state == :menu
    reset_and_start.call if %w[return space].include?(event.key)
  elsif state == :playing && event.key == 'space'
    velocity = -8
    hop_sound.play
  end
end

on :mouse_down do |event|
  next unless state == :menu && event.button?(:left)

  clicked = event.x.between?(btn_box.x, btn_box.x + btn_box.width) &&
            event.y.between?(btn_box.y, btn_box.y + btn_box.height)
  reset_and_start.call if clicked
end

show
