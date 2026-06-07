extends CharacterBody2D

@export var player_number = 1
@export var opponent: CharacterBody2D
@export var health = 100
@export var specialCount = 5


@onready var rect = $ColorRect
@onready var anim = $AnimationPlayer
@onready var punchImg = $PunchHitbox/punchImg
@onready var kickImg = $KickHitbox/kickImg
@onready var laserImg = $SineHitbox/laserImg
@onready var punch_hitbox = $PunchHitbox
@onready var kick_hitbox = $KickHitbox
@onready var laser_hitbox = $SineHitbox
@onready var fari = $Fari
@onready var marks = $marks
@onready var punch_sound = $punchSFX
@onready var kick_sound = $kickSFX
@onready var woosh = $woosh
@onready var highNoon = $highNoon
@onready var SHUTUP = $SHUTUP
@onready var laser = $laser

var isFlipped = false
var lastIsFlipped = false
var hasSpecial = false
var damage = 5
var specialHits = 0
var specialBar = 0
var specialReq = 5
var canPunch = true
var canKick = true

func _on_punch_hitbox_body_entered(body):

	if body != self and body.has_method("take_damage"):
		
		if hasSpecial:
			damage = 15
			if player_number == 1:
				
				damage = 20
			punch_sound.play()
				
			specialHits += 1
		else:
			punch_sound.play()
			damage = 5
			specialBar += 1
		
		body.take_damage(damage)
		
func _on_kick_hitbox_body_entered(body):
	if body != self and body.has_method("take_damage"):
		
		if hasSpecial and player_number==1:
			damage = 20
			specialHits += 1
		else:
			damage = 5
			specialBar += 1
		kick_sound.play()
		body.take_damage(damage)
		

func take_damage(amount):

	health -= amount

	

	if health <= 0:
		queue_free()
	

func silenceSpecial():
	pass
func sineSpecial():
	laserImg.visible = true
	

	if (isFlipped):
		
		laserImg.scale.x = -1
		laserImg.position.x = 124
	else:
		laserImg.scale.x = 1
		laserImg.position.x = 26.6486434936523

	
	laser_hitbox.monitoring = true

	
	laser.play()

	await get_tree().create_timer(0.15).timeout

	laser_hitbox.monitoring = false

	laserImg.visible = false
	
func _ready():
	punch_hitbox.monitoring = false
	kick_hitbox.monitoring = false
	laser_hitbox.monitoring = false
	punchImg.visible = false
	kickImg.visible = false
	laserImg.visible = false
	
	punch_hitbox.body_entered.connect(_on_punch_hitbox_body_entered)
	kick_hitbox.body_entered.connect(_on_kick_hitbox_body_entered)
	laser_hitbox.body_entered.connect(_on_punch_hitbox_body_entered)
	
	for child in get_parent().get_children():
		if child != self and child.has_method("take_damage"):
			opponent = child
			break
			
	if player_number == 2:
		scale.x = -1
		position.x=1000
		rect.color = "BLUE"
	if player_number == 1:
		marks.visible = false

	else:
		fari.visible = false


const SPEED = 300
const JUMP_FORCE = -500
const GRAVITY = 1200

var punchDist = 5
var kickDist = 6
var laserDist = 0
var offsetDist = 32
var lastHasSpecial = false

func _physics_process(delta):
	
		
	velocity.y += GRAVITY * delta

	var direction = 0
	if ((specialBar >= specialReq) and specialHits != 2):
		hasSpecial = true
	else:
		if specialHits == 2:
	
			specialHits = 0
			specialBar = 0
		hasSpecial = false
	# PLAYER 1 CONTROLS
	if player_number == 1:
		if hasSpecial != lastHasSpecial:
			SHUTUP.play()
			lastHasSpecial = hasSpecial
		if opponent:
			if opponent.global_position.x > global_position.x:
				kick_hitbox.position.x = punchDist 
				punch_hitbox.position.x = kickDist 
				isFlipped = false
			else:
				kick_hitbox.position.x = -(punchDist+ offsetDist)
				punch_hitbox.position.x = -(kickDist+ offsetDist)
				isFlipped = true
		if Input.is_key_pressed(KEY_A):
	
			direction -= 1

		if Input.is_key_pressed(KEY_D):
			direction += 1
			
		
			
		if Input.is_key_pressed(KEY_W) and is_on_floor():
			velocity.y = JUMP_FORCE

		if Input.is_key_pressed(KEY_F):
			
			punch()

		if Input.is_key_pressed(KEY_G):
			
			kick()

	# PLAYER 2 CONTROLS
	else:
		if hasSpecial != lastHasSpecial:
			highNoon.play()
			lastHasSpecial = hasSpecial
		if opponent:
			if opponent.global_position.x > global_position.x:
				kick_hitbox.position.x = -(punchDist + offsetDist)
				punch_hitbox.position.x = -(kickDist + offsetDist)
				laser_hitbox.position.x = -(laserDist +148)
				isFlipped = true
			else:
				kick_hitbox.position.x = punchDist
				punch_hitbox.position.x = kickDist
				laser_hitbox.position.x = laserDist 
				
				isFlipped = false
		if Input.is_key_pressed(KEY_LEFT):
			direction -= 1

		if Input.is_key_pressed(KEY_RIGHT):
			direction += 1
			
		
		if Input.is_key_pressed(KEY_UP) and is_on_floor():
			velocity.y = JUMP_FORCE

		if Input.is_key_pressed(KEY_L):
			if hasSpecial:
				
				sineSpecial()
			else:
				punch()

		if Input.is_key_pressed(KEY_K):
			kick()

	velocity.x = direction * SPEED

	
	if isFlipped!=lastIsFlipped:
		fari.scale.x *= -1
		marks.scale.x *= -1
		lastIsFlipped = isFlipped
	
	
	if specialBar>specialReq:
		specialBar = 5
	move_and_slide()

func punch():
	if !canPunch:
		return
		
	canPunch = false
	
	if hasSpecial:
		punchImg.color = "RED"
	else:
		punchImg.color = "WHITE"
	
	punchImg.visible = true
	if (isFlipped):
		anim.play("punch_left")
	else:
		anim.play("punch")
	
	lastIsFlipped = isFlipped
	punch_hitbox.monitoring = true
	
		
	woosh.play()
	await get_tree().create_timer(0.1).timeout

	punch_hitbox.monitoring = false
	
	punchImg.visible = false
	await get_tree().create_timer(0.3).timeout
	canPunch = true
func kick():
	if !canKick:
		return
		
	canKick = false
	
	if hasSpecial and player_number==1:
		kickImg.color = "RED"
	else:
		kickImg.color = "WHITE"
	kickImg.visible = true
	if (isFlipped):
		anim.play("kick_left")
	else:
		anim.play("kick")
	
	kick_hitbox.monitoring = true
	woosh.play()
	await get_tree().create_timer(0.15).timeout

	kick_hitbox.monitoring = false
	kickImg.visible = false
	await get_tree().create_timer(0.3).timeout
	canKick = true
