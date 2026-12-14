Aşağıda godot-goap reposunun (MIT) GERÇEK GDScript kodu var. Yalnız bu koda dayanarak Türkçe cevap ver; kodda olmayanı uydurma, emin değilsen 'kodda yok' de. Her iddiada dosya yolu ve fonksiyon adı ver.
1) GOAP planlayıcı nasıl çalışıyor: dünya durumu (state) nasıl tutuluyor, hedef (goal) ve eylem (action) nasıl tanımlanıyor, öncelik/maliyet, plan nasıl bulunuyor (algoritma), plan ne zaman yeniden kuruluyor. 2) Ajan (agent) döngüsü: algı → durum güncelleme → plan → eylem yürütme. 3) Örnek hedef/eylemler.
Son bölüm: 'Uyarlama için alınacaklar' — dosya yolu + fonksiyon listesi + bizim oyuna (Godot 4.8, ENet co-op, host otoriter, samuray vs lanetli yaratıklar) nasıl uyarlanır.

=== KOD ===
This file is a merged representation of a subset of the codebase, containing specifically included files, combined into a single document by Repomix.

# File Summary

## Purpose
This file contains a packed representation of a subset of the repository's contents that is considered the most important context.
It is designed to be easily consumable by AI systems for analysis, code review,
or other automated processes.

## File Format
The content is organized as follows:
1. This summary section
2. Repository information
3. Directory structure
4. Repository files (if enabled)
5. Multiple file entries, each consisting of:
  a. A header with the file path (## File: path/to/file)
  b. The full contents of the file in a code block

## Usage Guidelines
- This file should be treated as read-only. Any changes should be made to the
  original repository files, not this packed version.
- When processing this file, use the file path to distinguish
  between different files in the repository.
- Be aware that this file may contain sensitive information. Handle it with
  the same level of security as you would the original repository.

## Notes
- Some files may have been excluded based on .gitignore rules and Repomix's configuration
- Binary files are not included in this packed representation. Please refer to the Repository Structure section for a complete list of file paths, including binary files
- Only files matching these patterns are included: **/*.gd
- Files matching patterns in .gitignore are excluded
- Files matching default ignore patterns are excluded
- Files are sorted by Git change count (files with more changes are at the bottom)

# Directory Structure
```
goap/
  actions/
    build_firepit.gd
    calm_down.gd
    chop_tree.gd
    collect_from_wood_stock.gd
    find_cover.gd
    find_food.gd
  goals/
    calm_down.gd
    has_firepit.gd
    keep_fed.gd
    relax.gd
  action_planner.gd
  action.gd
  agent.gd
  goal.gd
  goap.gd
scenes/
  firepit.gd
  main.gd
  mushroom.gd
  satyr.gd
  tree.gd
  troll.gd
world/
  world_state.gd
```

# Files

## File: goap/actions/build_firepit.gd
```
extends GoapAction

class_name BuildFirepitAction

const Firepit = preload("res://scenes/firepit.tscn")


func get_clazz(): return "BuildFirepitAction"


func get_cost(_blackboard) -> int:
	return 1


func get_preconditions() -> Dictionary:
	return {
		"has_wood": true
	}


func get_effects() -> Dictionary:
	return {
		"has_firepit": true
	}


func perform(actor, delta) -> bool:
	var _closest_spot = WorldState.get_closest_element("firepit_spot", actor)

	if _closest_spot == null:
		return false

	if _closest_spot.position.distance_to(actor.position) < 20:
			var firepit = Firepit.instantiate()
			actor.get_parent().add_child(firepit)
			firepit.position = _closest_spot.position
			firepit.z_index = _closest_spot.z_index
			WorldState.set_state("has_wood", false)
			return true

	actor.move_to(actor.position.direction_to(_closest_spot.position), delta)

	return false
```

## File: goap/actions/calm_down.gd
```
extends GoapAction

class_name CalmDownAction


func get_clazz(): return "CalmDownAction"


func get_cost(_blackboard) -> int:
	return 1


func get_preconditions() -> Dictionary:
	return {
		"protected": true
	}


func get_effects() -> Dictionary:
	return {
		"is_frightened": false
	}


func perform(actor, _delta) -> bool:
	return actor.calm_down()
```

## File: goap/actions/chop_tree.gd
```
extends GoapAction

class_name ChopTreeAction

func get_clazz(): return "ChopTreeAction"


func is_valid() -> bool:
	return WorldState.get_elements("tree").size() > 0


func get_cost(blackboard) -> int:
	if blackboard.has("position"):
		var closest_tree = WorldState.get_closest_element("tree", blackboard)
		return int(closest_tree.position.distance_to(blackboard.position) / 7)
	return 3


func get_preconditions() -> Dictionary:
	return {}


func get_effects() -> Dictionary:
	return {
		"has_wood": true
	}


func perform(actor, delta) -> bool:
	var _closest_tree = WorldState.get_closest_element("tree", actor)

	if _closest_tree:
		if _closest_tree.position.distance_to(actor.position) < 10:
				if actor.chop_tree(_closest_tree):
					WorldState.set_state("has_wood", true)
					return true
				return false
		else:
			actor.move_to(actor.position.direction_to(_closest_tree.position), delta)

	return false
```

## File: goap/actions/collect_from_wood_stock.gd
```
extends GoapAction

class_name CollectFromWoodStockAction

func get_clazz(): return "CollectFromWoodStockAction"


func is_valid() -> bool:
	return WorldState.get_elements("wood_stock").size() > 0


func get_cost(blackboard) -> int:
	if blackboard.has("position"):
		var closest_tree = WorldState.get_closest_element("wood_stock", blackboard)
		return int(closest_tree.position.distance_to(blackboard.position) / 5)
	return 5


func get_preconditions() -> Dictionary:
	return {}


func get_effects() -> Dictionary:
	return {
		"has_wood": true,
	}


func perform(actor, delta) -> bool:
	var closest_stock = WorldState.get_closest_element("wood_stock", actor)

	if closest_stock:
		if closest_stock.position.distance_to(actor.position) < 10:
			closest_stock.queue_free()
			WorldState.set_state("has_wood", true)
			return true
		else:
			actor.move_to(actor.position.direction_to(closest_stock.position), delta)

	return false
```

## File: goap/actions/find_cover.gd
```
extends GoapAction

class_name FindCoverAction


func get_clazz(): return "FindCoverAction"


func get_cost(_blackboard) -> int:
	return 1


func get_preconditions() -> Dictionary:
	return {}


func get_effects() -> Dictionary:
	return {
		"protected": true
	}


func perform(actor, delta) -> bool:
	var closest_cover = WorldState.get_closest_element("cover", actor)

	if closest_cover == null:
		return false

	if closest_cover.position.distance_to(actor.position) < 1:
		return true

	actor.move_to(actor.position.direction_to(closest_cover.position), delta)
	return false
```

## File: goap/actions/find_food.gd
```
extends GoapAction

class_name FindFoodAction


func get_clazz(): return "FindFoodAction"


func get_cost(_blackboard) -> int:
	return 1


func get_preconditions() -> Dictionary:
	return {}


func get_effects() -> Dictionary:
	return {
		"is_hungry": false
	}


func perform(actor, delta) -> bool:
	var closest_food = WorldState.get_closest_element("food", actor)

	if closest_food == null:
		return false

	if closest_food.position.distance_to(actor.position) < 5:
		WorldState.set_state("hunger", WorldState.get_state("hunger") - closest_food.nutrition)
		closest_food.queue_free()
		return true

	actor.move_to(actor.position.direction_to(closest_food.position), delta)
	return false
```

## File: goap/goals/calm_down.gd
```
extends GoapGoal

class_name CalmDownGoal

func get_clazz(): return "CalmDownGoal"

func is_valid() -> bool:
	return WorldState.get_state("is_frightened", false)


func priority() -> int:
	return 10


func get_desired_state() -> Dictionary:
	return {
		"is_frightened": false
	}
```

## File: goap/goals/has_firepit.gd
```
extends GoapGoal

class_name KeepFirepitBurningGoal

func get_clazz(): return "KeepFirepitBurningGoal"


func is_valid() -> bool:
	return WorldState.get_elements("firepit").size() == 0


func priority() -> int:
	return 1


func get_desired_state() -> Dictionary:
	return {
		"has_firepit": true
	}
```

## File: goap/goals/keep_fed.gd
```
extends GoapGoal

class_name KeepFedGoal

func get_clazz(): return "KeepFedGoal"

# This is not a valid goal when hunger is less than 50.
func is_valid() -> bool:
	return WorldState.get_state("hunger", 0)  > 50 and WorldState.get_elements("food").size() > 0


func priority() -> int:
	return 1 if WorldState.get_state("hunger", 0) < 75 else 2


func get_desired_state() -> Dictionary:
	return {
		"is_hungry": false
	}
```

## File: goap/goals/relax.gd
```
extends GoapGoal

class_name RelaxGoal

func get_clazz(): return "RelaxGoal"

# relax will always be available
func is_valid() -> bool:
	return true


# relax has lower priority compared to other goals
func priority() -> int:
	return 0
```

## File: goap/action_planner.gd
```
#
# Planner. Goap's heart.
#
extends Node

class_name GoapActionPlanner

var _actions: Array


#
# set actions available for planning.
# this can be changed in runtime for more dynamic options.
#
func set_actions(actions: Array):
	_actions = actions


#
# Receives a Goal and an optional blackboard.
# Returns a list of actions to be executed.
#
func get_plan(goal: GoapGoal, blackboard = {}) -> Array:
	print("Goal: %s" % goal.get_clazz())
	WorldState.console_message("Goal: %s" % goal.get_clazz())
	var desired_state = goal.get_desired_state().duplicate()

	if desired_state.is_empty():
		return []

	return _find_best_plan(goal, desired_state, blackboard)



func _find_best_plan(goal, desired_state, blackboard):
  # goal is set as root action. It does feel weird
  # but the code is simpler this way.
	var root = {
		"action": goal,
		"state": desired_state,
		"children": []
	}

  # build plans will populate root with children.
  # In case it doesn't find a valid path, it will return false.
	if _build_plans(root, blackboard.duplicate()):
		var plans = _transform_tree_into_array(root, blackboard)
		return _get_cheapest_plan(plans)

	return []


#
# Compares plan's cost and returns
# actions included in the cheapest one.
#
func _get_cheapest_plan(plans):
	var best_plan
	for p in plans:
		_print_plan(p)
		if best_plan == null or p.cost < best_plan.cost:
			best_plan = p
	return best_plan.actions


#
# Builds graph with actions. Only includes valid plans (plans
# that achieve the goal).
#
# Returns true if the path has a solution.
#
# This function uses recursion to build the graph. This is
# necessary because any new action included in the graph may
# add pre-conditions to the desired state that can be satisfied
# by previously considered actions, meaning, on every step we
# need to iterate from the beginning to find all solutions.
#
# Be aware that for simplicity, the current implementation is not protected from
# circular dependencies. This is easy to implement though.
#
func _build_plans(step, blackboard):
	var has_followup = false

  # each node in the graph has it's own desired state.
	var state = step.state.duplicate()
  # checks if the blackboard contains data that can
  # satisfy the current state.
	for s in step.state:
		if state[s] == blackboard.get(s):
			state.erase(s)

  # if the state is empty, it means this branch already
  # found the solution, so it doesn't need to look for
  # more actions
	if state.is_empty():
		return true

	for action in _actions:
		if not action.is_valid():
			continue

		var should_use_action = false
		var effects = action.get_effects()
		var desired_state = state.duplicate()

	# check if action should be used, i.e. it
	# satisfies at least one condition from the
	# desired state
		for s in desired_state:
			if desired_state[s] == effects.get(s):
				desired_state.erase(s)
				should_use_action = true

		if should_use_action:
			# adds actions pre-conditions to the desired state
			var preconditions = action.get_preconditions()
			for p in preconditions:
				desired_state[p] = preconditions[p]

			var s = {
				"action": action,
				"state": desired_state,
				"children": []
				}

			# if desired state is empty, it means this action
			# can be included in the graph.
			# if it's not empty, _build_plans is called again (recursively) so
			# it can try to find actions to satisfy this current state. In case
			# it can't find anything, this action won't be included in the graph.
			if desired_state.is_empty() or _build_plans(s, blackboard.duplicate()):
				step.children.push_back(s)
				has_followup = true

	return has_followup


#
# Transforms graph with actions into list of actions and calculates
# the cost by summing actions' cost
#
# Returns list of plans.
#
func _transform_tree_into_array(p, blackboard):
	var plans = []

	if p.children.size() == 0:
		plans.push_back({ "actions": [p.action], "cost": p.action.get_cost(blackboard) })
		return plans

	for c in p.children:
		for child_plan in _transform_tree_into_array(c, blackboard):
			if p.action.has_method("get_cost"):
				child_plan.actions.push_back(p.action)
				child_plan.cost += p.action.get_cost(blackboard)
			plans.push_back(child_plan)
	return plans


#
# Prints plan. Used for Debugging only.
#
func _print_plan(plan):
	var actions = []
	for a in plan.actions:
		actions.push_back(a.get_clazz())
	print({"cost": plan.cost, "actions": actions})
	WorldState.console_message({"cost": plan.cost, "actions": actions})
```

## File: goap/action.gd
```
#
# Action Contract
#
extends Node

class_name GoapAction


#
# This indicates if the action should be considered or not.
#
# Currently I'm using this method only during planning, but it could
# also be used during execution to abort the plan in case the world state
# does not allow this action anymore.
#
func is_valid() -> bool:
	return true


#
# Action Cost. This is a function so it handles situational costs, when the world
# state is considered when calculating the cost.
#
# Check "./actions/chop_tree.gd" for a situational cost example.
#
func get_cost(_blackboard) -> int:
	return 1000

#
# Action requirements.
# Example:
# {
#   "has_wood": true
# }
#
func get_preconditions() -> Dictionary:
	return {}


#
# What conditions this action satisfies
#
# Example:
# {
#   "has_wood": true
# }
func get_effects() -> Dictionary:
	return {}


#
# Action implementation called on every loop.
# "actor" is the NPC using the AI
# "delta" is the time in seconds since last loop.
#
# Returns true when the task is complete.
#
# Check "./actions/chop_tree.gd" for example.
#
# I decided to have actions owning their logic, but this
# is up to you. You could have another script to handle this
# or even let your NPC decide how to handle the action. In other words,
# your NPC could just receive the action name and decide what to do.
#
func perform(_actor, _delta) -> bool:
	return false
```

## File: goap/agent.gd
```
#
# This script integrates the actor (NPC) with goap.
# In your implementation you could have this logic
# inside your NPC script.
#
# As good practice, I suggest leaving it isolated like
# this, so it makes re-use easy and it doesn't get tied
# to unrelated implementation details (movement, collisions, etc)
extends Node

class_name GoapAgent

var _goals
var _current_goal
var _current_plan
var _current_plan_step = 0

var _actor

#
# On every loop this script checks if the current goal is still
# the highest priority. if it's not, it requests the action planner a new plan
# for the new high priority goal.
#
func _process(delta):
	var goal = _get_best_goal()
	if _current_goal == null or goal != _current_goal:
	# You can set in the blackboard any relevant information you want to use
	# when calculating action costs and status. I'm not sure here is the best
	# place to leave it, but I kept here to keep things simple.
		var blackboard = {
			"position": _actor.position,
			}

		for s in WorldState._state:
			blackboard[s] = WorldState._state[s]

		_current_goal = goal
		_current_plan = Goap.get_action_planner().get_plan(_current_goal, blackboard)
		_current_plan_step = 0
	else:
		_follow_plan(_current_plan, delta)


func init(actor, goals: Array):
	_actor = actor
	_goals = goals


#
# Returns the highest priority goal available.
#
func _get_best_goal():
	var highest_priority

	for goal in _goals:
		if goal.is_valid() and (highest_priority == null or goal.priority() > highest_priority.priority()):
			highest_priority = goal

	return highest_priority


#
# Executes plan. This function is called on every game loop.
# "plan" is the current list of actions, and delta is the time since last loop.
#
# Every action exposes a function called perform, which will return true when
# the job is complete, so the agent can jump to the next action in the list.
#
func _follow_plan(plan, delta):
	if plan.size() == 0:
		return

	var is_step_complete = plan[_current_plan_step].perform(_actor, delta)
	if is_step_complete and _current_plan_step < plan.size() - 1:
		_current_plan_step += 1
```

## File: goap/goal.gd
```
#
# Goal contract
#
extends Node

class_name GoapGoal


#
# This indicates if the goal should be considered or not.
# Sometimes instead of changing the priority, it is easier to
# not even consider the goal. i.e. Ignore combat related goals
# when there are not enemies nearby.
#
func is_valid() -> bool:
	return true

#
# Returns goals priority. This priority can be dynamic. Check
# `./goals/keep_fed.gd` for an example of dynamic priority.
#
func priority() -> int:
	return 1

#
# Plan's desired state. This is usually referred as desired world
# state, but it doesn't need to match the raw world state.
#
# For example, in your world state you may store "hunger" as a number, but inside your
# goap you can deal with it as "is_hungry".
func get_desired_state() -> Dictionary:
	return {}
```

## File: goap/goap.gd
```
# This class is an Autoload accessible globaly.
# It initialises a GoapActionPlanner with the available
# actions.
#
# In your game, you might want to have different planners
# for different enemy/npc types, and even change the set
# of actions in runtime.
#
# This example keeps things simple, creating only one planner
# with pre-defined actions.
#
extends Node

var _action_planner =  GoapActionPlanner.new()

func _ready():
	_action_planner.set_actions([
		BuildFirepitAction.new(),
		ChopTreeAction.new(),
		CollectFromWoodStockAction.new(),
		CalmDownAction.new(),
		FindCoverAction.new(),
		FindFoodAction.new(),
	])


func get_action_planner() -> GoapActionPlanner:
	return _action_planner
```

## File: scenes/firepit.gd
```
extends Node2D

func _process(_delta):
	$label.text = str(ceil($timer.time_left))

func _on_timer_timeout():
	queue_free()
```

## File: scenes/main.gd
```
extends Node2D


@onready var _hunger_field = $HUD/VBoxContainer/MarginContainer/HBoxContainer/hunger


func _on_hanger_timer_timeout():
	_hunger_field.value = WorldState.get_state("hunger", 0)
	if _hunger_field.value < 100:
		_hunger_field.value += 2

	WorldState.set_state("hunger", _hunger_field.value)


func _on_reload_pressed():
	WorldState.clear_state()
	# warning-ignore:return_value_discarded
	self.get_tree().reload_current_scene()


func _on_pause_pressed():
	get_tree().paused = not get_tree().paused
	$HUD/VBoxContainer/MarginContainer/HBoxContainer/pause.text = (
		"Resume" if get_tree().paused else "Pause"
	)


func _on_console_pressed():
	var console = get_tree().get_nodes_in_group("console")[0]
	console.visible = not console.visible
	$HUD/VBoxContainer/MarginContainer/HBoxContainer/console.text = (
		"Hide Console" if console.visible else "Show Console"
	)
```

## File: scenes/mushroom.gd
```
extends StaticBody2D

@export var nutrition = 30
```

## File: scenes/satyr.gd
```
#
# This NPC uses GOAP as AI. This script handles
# Only NPC related stuff, like moving and animations.

# All AI related code is inside GoapAgent.
#
# This is optional, but I usually like to have my AI code
# separated from the "dumb" modules that handle the basic low
# level stuff, this allows me to use the same Agent in different
# nodes.
#
extends CharacterBody2D

var is_moving = false
var is_attacking = false

func _ready():
  # Here is where I define which goals are available for this
  # npc. In this implementation, goals priority are calculated
  # dynamically. Depending on your use case you might want to
  # have a way to define different goal priorities depending on
  # npc.
	var agent = GoapAgent.new()
	agent.init(self, [
		KeepFirepitBurningGoal.new(),
		KeepFedGoal.new(),
		CalmDownGoal.new(),
		RelaxGoal.new()
	])
	
	add_child(agent)


func _process(_delta):
	$labels/labels/afraid_label.visible = WorldState.get_state("is_frightened", false)
	$labels/labels/hungry_label.visible = WorldState.get_state("hunger", 0) >= 50

	if is_attacking:
		$body.play("attack")
	elif is_moving:
		is_moving = false
	else:
		$body.play("idle")



func move_to(direction, delta):
	is_moving = true
	is_attacking = false
	$body.play("run")
	if direction.x > 0:
		turn_right()
	else:
		turn_left()

  # warning-ignore:return_value_discarded
	move_and_collide(direction * delta * 100)



func turn_right():
	if not $body.flip_h:
		return

	$body.flip_h = false


func turn_left():
	if $body.flip_h:
		return

	$body.flip_h = true


func chop_tree(tree):
	var is_finished = tree.chop()
	is_attacking = not is_finished
	return is_finished


func calm_down():
	if WorldState.get_state("is_frightened") == false:
		return true

	if $calm_down_timer.is_stopped():
		$calm_down_timer.start()

	return false


func _on_detection_radius_body_entered(body):
	if body.is_in_group("troll"):
		WorldState.set_state("is_frightened", true)


func _on_calm_down_timer_timeout():
	WorldState.set_state("is_frightened", false)
```

## File: scenes/tree.gd
```
extends StaticBody2D


var _hp = 3


func chop():
	if not $chop_cooldown.is_stopped():
		return false

	_hp -= 1
	if _hp == 0:
		queue_free()
		return true
	$chop_cooldown.start()
	return false
```

## File: scenes/troll.gd
```
# This NPC does not use GOAP.
# This is just a simple script which chooses
# a random position in the scene to move to.
extends CharacterBody2D

var _target


func _ready():
	_pick_random_position()
	$body.play("run")


func _process(delta):
	if self.position.distance_to(_target) > 1 :
		var direction = self.position.direction_to(_target)
		if direction.x > 0:
			turn_right()
		else:
			turn_left()

	# warning-ignore:return_value_discarded
		move_and_collide(direction * delta * 100)
	else:
		$body.play("idle")
		$rest_timer.start()
		set_process(false)


func _pick_random_position():
	randomize()
	_target = Vector2(randi() % 445 + 5, randi() % 245 + 5)


func _on_rest_timer_timeout():
	_pick_random_position()
	$body.play("run")
	set_process(true)


func turn_right():
	if not $body.flip_h:
		return

	$body.flip_h = false
	$RayCast2D.target_position *= -1


func turn_left():
	if $body.flip_h:
		return

	$body.flip_h = true
	$RayCast2D.target_position *= -1
```

## File: world/world_state.gd
```
extends Node

var _state = {
}


func get_state(state_name, default = null):
	return _state.get(state_name, default)


func set_state(state_name, value):
	_state[state_name] = value


func clear_state():
	_state = {}


func get_elements(group_name):
	return self.get_tree().get_nodes_in_group(group_name)


func get_closest_element(group_name, reference):
	var elements = get_elements(group_name)
	var closest_element
	var closest_distance = 10000000

	for element in elements:
		var distance = reference.position.distance_to(element.position)
		if  distance < closest_distance:
			closest_distance = distance
			closest_element = element

	return closest_element


func console_message(object):
	var console = get_tree().get_nodes_in_group("console")[0] as TextEdit
	console.text += "\n%s" % str(object)
	console.set_caret_line(console.get_line_count())
```
