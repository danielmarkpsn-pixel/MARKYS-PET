extends Control
# The shop and the held item share the same original painted assets.
const TOOLS:=preload("res://assets/items.webp")
const SERVINGS:=preload("res://assets/care_servings.webp")
const FRUIT:=preload("res://assets/fruit_bites.webp")
const FOOD1:=preload("res://assets/meal_food_1.webp")
const FOOD2:=preload("res://assets/meal_food_2.webp")
const Meal=preload("res://scripts/draco_meal.gd")
var item:Dictionary={}
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw()->void:
	paint(self,size/2,minf(size.x,size.y)*.43,item)
static func paint(node:CanvasItem,p:Vector2,r:float,d:Dictionary)->void:
	if d.is_empty(): return
	var tex:Texture2D=SERVINGS
	var region:=Rect2(0,0,192,192)
	var tint:=Color.WHITE
	match d.form:
		"fruit":
			var index:=Meal.FOODS.find(str(d.key))
			if index>=0:
				tex=FOOD1 if index<3 else FOOD2
				region=Rect2(0,(index%3)*181.0,181,181)
			else:
				tex=FRUIT;region=Rect2(0,0,256,256)
		"bowl": region.position.y=192.0
		"cookie": pass
		"soap": tex=TOOLS;region=Rect2(512,0,256,256)
		_:
			region.position.y=384.0
			tint=Color.WHITE.lerp(Color(d.color),.22)
	node.draw_texture_rect_region(tex,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),region,tint)
