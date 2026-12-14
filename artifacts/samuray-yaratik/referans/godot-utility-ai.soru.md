Aşağıda godot-utility-ai reposunun (MIT) GERÇEK GDScript kodu var. Yalnız bu koda dayanarak Türkçe cevap ver; kodda olmayanı uydurma, emin değilsen 'kodda yok' de. Her iddiada dosya yolu ve fonksiyon adı ver.
1) Utility AI nasıl çalışıyor: girdi (consideration), eğri (curve), puan birleştirme, karar seçimi. 2) Ajan döngüsü ve kaç saniyede bir karar. 3) Örnek kararlar.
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
addons/
  utility_ai/
    core/
      utility_ai_behavior.gd
      utility_ai_consideration.gd
      utility_ai_option.gd
      utility_ai_response_curve.gd
      utility_ai.gd
    editor/
      response_curve_inspector.gd
    plugin.gd
examples/
  agents/
    agent_example.gd
    agent_needs.gd
    agent.gd
    needs_observer.gd
    state_observer.gd
  utility_context.gd
tests/
  test_aggregation.gd
  test_response_curve.gd
  test_selection.gd
```

# Files

## File: addons/utility_ai/core/utility_ai_behavior.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: MIT
class_name UtilityAIBehavior
extends Resource
## Determines the utility of an action.
##
## A behavior has a [member name] (for debugging purposes), a list of
## [member considerations] that must be evaluated to calculate utility, and a
## value denoting the [member aggregation] process used to combine the utility
## scores calculated for each consideration.

## How utility scores should be combined.
enum AggregationType {
	PRODUCT,  ## Utility scores should be multiplied together.
	AVERAGE,  ## Utility scores should be averaged.
	MAXIMUM,  ## All utility scores except the maximum should be discarded.
	MINIMUM,  ## All utility scores except the minimum should be discarded.
}

## A descriptive name for this behavior.
## [br][br]
## [b]Note[/b]: This value is not used by the UtilityAI plugin in any way, but
## may be useful for debugging.
@export var name: StringName

## How the final utility score for this behavior should be computed from the
## utility scores for each consideration.
@export var aggregation: AggregationType = AggregationType.PRODUCT

## A list of [UtilityAIConsideration] objects that should be used to evaluate
## the utility of this behavior.
@export var considerations: Array[UtilityAIConsideration] = []


func _init(
	p_name: StringName = "",
	p_aggregation: AggregationType = AggregationType.PRODUCT,
	p_considerations: Array[UtilityAIConsideration] = []
):
	name = p_name
	aggregation = p_aggregation
	considerations = p_considerations


func _aggregate(scores: Array[float]) -> float:
	match aggregation:
		AggregationType.PRODUCT:
			return scores.reduce(func(accum, x): return accum * x)

		AggregationType.AVERAGE:
			return scores.reduce(func(accum, x): return accum + x) / len(scores)

		AggregationType.MAXIMUM:
			return scores.max()

		AggregationType.MINIMUM:
			return scores.min()

	push_error("Unrecognized AggregationType: %d" % [aggregation])
	return 0


## Calculate the utility of this behavior in the specified context.
func evaluate(context: Variant) -> float:
	var scores: Array[float] = []
	for consideration in considerations:
		var score := consideration.evaluate(context)
		scores.append(score)
	return _aggregate(scores)


func _to_string() -> String:
	return (
		"[<UtilityAIBehavior#%d>: %s, %s, %s]"
		% [self.get_instance_id(), name, aggregation, considerations]
	)
```

## File: addons/utility_ai/core/utility_ai_consideration.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: MIT
class_name UtilityAIConsideration
extends Resource
## Describes an input variable and its impact upon utility calculations.
##
## A consideration is a mapping between an [member input_key] and the
## [member response_curve] that should be used to calculate a utility score.

## The name of the input variable, which must be the name of a property in the
## decision context that will be passed to [method evaluate].
@export var input_key: String

## Whether to invert the value (i.e., by subtracting it from 1) before
## using it to calculate utility.
@export var invert: bool

## Describes the mapping from input values to utility scores.
@export var response_curve: UtilityAIResponseCurve


func _init(
	p_input_key: String = "", p_invert: bool = false, p_response_curve = null
):
	input_key = p_input_key
	invert = p_invert
	response_curve = p_response_curve


## Calculate the utility of this consideration in the specified decision context.
func evaluate(context: Variant) -> float:
	var x: float = context.get(input_key)
	if invert:
		x = 1 - x
	return response_curve.evaluate(x)


func _to_string() -> String:
	return (
		"[<UtilityAIConsideration#%d>: %s, %s, %s]"
		% [self.get_instance_id(), input_key, invert, response_curve]
	)
```

## File: addons/utility_ai/core/utility_ai_option.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: MIT
@tool
class_name UtilityAIOption
extends Resource
## Describes a single option to evaluate.
##
## An option pairs a [member behavior] with the specific decision
## [member context] in which it should be evaluated. An option can also store
## an optional [member action] that should be triggered in the event that this
## option is chosen.

## The behavior that will drive the evaluation of this option's utility.
@export var behavior: UtilityAIBehavior

## The specific decision context that should be used to evaluate this option.
## [br][br]
## [b]Note[/b]: Anything can be used as a decision context, as long as it
## provides a [code]get()[/code] method that allows considerations to look-up
## the values of input values. Common examples include: a [Resource]
## describing an agent's state, or a [Dictionary] mapping input keys to input
## values.
var context: Variant

## An optional value describing any action(s) that should be triggered in the
## event that this option is chosen.
## [br][br]
## [b]Note[/b]: This variable is not used by the plugin, but can be used to
## associate a [UtilityAIOption] with an action. Anything can be used as an
## action, but common examples include: a [Callable] that directly affects
## gameplay, a [Dictionary] of values to pass to some other function, or a
## [Resource] describing the chosen action.
var action: Variant


func _init(
	p_behavior: UtilityAIBehavior = null,
	p_context: Variant = null,
	p_action: Variant = null
):
	behavior = p_behavior
	context = p_context
	action = p_action


## Calculate the utility of this option, using [member behavior] and
## [member context]. Equivalent to calling:
## [code]behavior.evaluate(context)[/code].
func evaluate() -> float:
	return behavior.evaluate(context)


func _to_string() -> String:
	return (
		"[<UtilityAIOption#%d>: %s, %s, %s]"
		% [self.get_instance_id(), action, behavior, context]
	)


# The fake "action_type" property exposed by _set, _get and _get_property_list()
# is a workaround for the lack of Inspector support for editing Variant
func _set(property: StringName, value: Variant) -> bool:
	if property == "action_type":
		match value:
			TYPE_NIL:
				action = null
			TYPE_STRING:
				action = String()
			TYPE_OBJECT:
				action = Object.new()
			TYPE_DICTIONARY:
				action = Dictionary()
			TYPE_ARRAY:
				action = Array()
		notify_property_list_changed()
		return true
	return false


func _get(property: StringName) -> Variant:
	if property == "action_type":
		return typeof(action)
	return null


func _get_property_list():
	var properties = []
	properties.append(
		{
			"name": "action_type",
			"type": TYPE_INT,
			"usage": PROPERTY_USAGE_EDITOR,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": "Variant:0,String:4,Object:24,Dictionary:27,Array:28"
		}
	)
	properties.append(
		{
			"name": "action",
			"type": get("action_type"),
			"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_NIL_IS_VARIANT,
			"hint": PROPERTY_HINT_NONE,
		}
	)
	return properties
```

## File: addons/utility_ai/core/utility_ai_response_curve.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: MIT
@tool
class_name UtilityAIResponseCurve
extends Curve
## A curve used to calculate utility from a value.
##
## A [UtilityAIResponseCurve] describes a relationship between a normalized
## input value (i.e., an input value in the range [i][0, 1][/i]) and the desired
## utility value.
## [br][br]
## The response curve is stored as a sequence of points managed by [Curve], and
## can therefore represent any arbitrary piecewise function. For convenience, a
## number of built-in curves that are typically used in utility systems
## (binary, linear, exponential and logistic curve) are also available.
## [br][br]
## The utility value associated with a given input value can be calculated by
## calling the [method evaluate] method.
## [br][br]
## [b]Warning[/b]: Although the [method sample] method inherited from [Curve]
## may also be used to calculate utility, this is not recommended. In a future
## version of the plugin, the behavior of these functions may not be identical.

## Whether this curve is one of several built-in types, or a custom curve.
enum CurveType {
	BINARY,  ## A curve that is 0 until a threshold, then 1 afterwards.
	LINEAR,  ## A straight line between two points.
	EXPONENTIAL,  ## A simple curve with x raised to the specified power.
	LOGISTIC,  ## An S-shaped curve, similar to a smoothed binary curve.
	CUSTOM,  ## A custom [Curve] described by a sequence of points.
}

## The type of the curve, as represented by an [enum CurveType].
@export var curve_type: CurveType = CurveType.CUSTOM:
	set = _set_curve_type

## The exponent of the curve (if applicable).
@export_range(1, 100) var exponent: int = 1:
	set(value):
		exponent = value
		_update_points()

## The slope of the curve (if applicable).
@export_range(0, 100) var slope: int = 1:
	set(value):
		slope = value
		_update_points()

## The amount to shift the curve along the x-axis.
@export_range(-1.0, +1.0) var x_shift: float = 0.0:
	set(value):
		x_shift = value
		_update_points()

## The amount to shift the curve along the y-axis.
@export_range(-1.0, +1.0) var y_shift: float = 0.0:
	set(value):
		y_shift = value
		_update_points()

var _ignore_changed := false


func _is_utility_ai_response_curve():
	pass


func _init(p_curve_type: CurveType = CurveType.CUSTOM, arg: Variant = null):
	changed.connect(_on_changed)

	curve_type = p_curve_type
	match p_curve_type:
		CurveType.CUSTOM:
			if arg != null:
				if not arg is Curve:
					push_error("For CUSTOM curve, arg must be a Curve")
				else:
					_data = arg._data
		_:
			if arg != null:
				if not arg is Dictionary:
					push_error("For non-CUSTOM curve, arg must be a Dictionary")
				else:
					if "exponent" in arg:
						exponent = arg.get("exponent")
					if "slope" in arg:
						slope = arg.get("slope")
					if "x_shift" in arg:
						x_shift = arg.get("x_shift")
					if "y_shift" in arg:
						y_shift = arg.get("y_shift")


func _set_curve_type(p_curve_type: CurveType):
	curve_type = p_curve_type
	notify_property_list_changed()

	exponent = 1
	slope = 1
	x_shift = 0.0
	y_shift = 0.0

	match curve_type:
		CurveType.EXPONENTIAL:
			exponent = 2
		CurveType.LOGISTIC:
			exponent = 10

	_update_points()


func _clamp(x: float) -> float:
	return clampf(x, 0.0, 1.0)


func _add_points(f: Callable, npoints: int = 10) -> void:
	for i in range(0, npoints + 1):
		var x := float(i) / npoints
		var y := f.call(x)
		add_point(
			Vector2(x, y), 0, 0, Curve.TANGENT_LINEAR, Curve.TANGENT_LINEAR
		)


func _update_points(npoints: int = 10) -> void:
	if curve_type == CurveType.CUSTOM:
		return

	_ignore_changed = true

	clear_points()

	if curve_type == CurveType.BINARY:
		var threshold := _clamp(0.5 + x_shift)
		var lo := _clamp(0.0 + y_shift)
		var hi := _clamp(1.0 + y_shift)
		if threshold == 0:
			add_point(Vector2(0, hi))
			add_point(Vector2(1, hi))
		else:
			# This ordering of add_point() is required for correct behavior.
			# Godot otherwise inverts the order of points 2 and 3.
			add_point(Vector2(0, lo))
			add_point(Vector2(threshold, hi))
			add_point(Vector2(threshold, lo))
			add_point(Vector2(1, hi))
	elif curve_type == CurveType.LINEAR:
		var linear = func(x): return _clamp(slope * (x - x_shift) + y_shift)
		_add_points(linear, npoints)
	elif curve_type == CurveType.EXPONENTIAL:
		var exponential = func(x): return _clamp(
			slope * pow(x - x_shift, exponent) + y_shift
		)
		_add_points(exponential, npoints)
	elif curve_type == CurveType.LOGISTIC:
		var logistic = func(x): return _clamp(
			slope / (1.0 + exp(-exponent * (x - 0.5 - x_shift))) + y_shift
		)
		_add_points(logistic, npoints)

	_ignore_changed = false


func _on_changed() -> void:
	if _ignore_changed:
		return
	if curve_type != CurveType.CUSTOM:
		_set_curve_type(CurveType.CUSTOM)


## Returns the utility value for the input value [code]x[/code].
func evaluate(x: float) -> float:
	return super.sample(x)


func _to_string() -> String:
	const NAMES := {
		CurveType.BINARY: "BINARY",
		CurveType.LINEAR: "LINEAR",
		CurveType.EXPONENTIAL: "EXPONENTIAL",
		CurveType.LOGISTIC: "LOGISTIC",
		CurveType.CUSTOM: "CUSTOM",
	}

	if curve_type == CurveType.CUSTOM:
		return (
			"[<UtilityAIResponseCurve#%d>: %s]"
			% [self.get_instance_id(), "CUSTOM"]
		)

	var name: String = NAMES[curve_type]
	var fmt := "[<UtilityAIResponseCurve#%d>: %s, (%d, %d, %f, %f)]"
	return (
		fmt % [self.get_instance_id(), name, exponent, slope, x_shift, y_shift]
	)
```

## File: addons/utility_ai/core/utility_ai.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: MIT
class_name UtilityAI
## A plugin for building utility-based AI in Godot.
##
## A number of common functions for working with instances of other UtilityAI
## classes are provided as static functions in the UtilityAI class.


## Choose randomly between the highest-scoring options. An option is considered
## one of the highest-scoring options if it is within the specified tolerance of
## the option(s) with the maximum score.
static func choose_highest(
	options: Array[UtilityAIOption], tolerance: float = 0.0
) -> UtilityAIOption:
	# Calculate the scores for every option.
	var scores := {}
	for option in options:
		scores[option] = option.evaluate()

	# Identify the highest-scoring options by sorting them.
	options.sort_custom(func(a, b): return scores[a] < scores[b])

	# Choose randomly between all options within the specified tolerance.
	var high_score: float = scores[options[len(options) - 1]]
	var within_tolerance := func(o): return (
		absf(high_score - scores[o]) <= tolerance
	)
	return options.filter(within_tolerance).pick_random()


## Choose randomly between all options. The probability of choosing a specific
## option is based on its calculated utility.
## [br][br]
## [b]Note[/b]: This function does not require the utility values associated
## with the options to sum to 1.
static func choose_random(options: Array[UtilityAIOption]) -> UtilityAIOption:
	# Choose a random number between [0, sum)
	var sum := options.reduce(func(accum, x): return accum + x.score, 0.0)
	var rand := randf_range(0, sum)

	# Find the first value bigger than rand
	var running_total := 0.0
	for option in options:
		running_total += option.score
		if running_total >= rand:
			return option
	return options.back()


## Sample the value of the binary curve described by the optional arguments.
static func sample_binary(x: float, x_shift := 0.0, y_shift := 0.0) -> float:
	var threshold := clampf(0.5 + x_shift, 0.0, 1.0)
	var lo := clampf(0.0 + y_shift, 0.0, 1.0)
	var hi := clampf(1.0 + y_shift, 0.0, 1.0)
	if x < threshold and not is_equal_approx(x, threshold):
		return lo
	return hi


## Sample the value of the linear curve described by the optional arguments.
static func sample_linear(
	x: float, x_shift := 0.0, y_shift := 0.0, slope := 1
) -> float:
	return clampf(slope * (x - x_shift) + y_shift, 0.0, 1.0)


## Sample the value of the exponential curve described by the optional arguments.
static func sample_exponential(
	x: float, x_shift := 0.0, y_shift := 0.0, slope := 1, exponent := 2
) -> float:
	return clampf(slope * pow(x - x_shift, exponent) + y_shift, 0.0, 1.0)


## Sample the value of the logistic curve described by the optional arguments.
static func sample_logistic(
	x: float, x_shift := 0.0, y_shift := 0.0, slope := 1, exponent := 1
) -> float:
	return clampf(
		slope / (1.0 + exp(-exponent * (x - 0.5 - x_shift))) + y_shift, 0.0, 1.0
	)
```

## File: addons/utility_ai/editor/response_curve_inspector.gd
```
# Copyright (C) 2023 John Pennycook
# SPDX-License-Identifier: MIT
@tool
extends EditorInspectorPlugin


func _can_handle(object):
	return object.has_method("_is_utility_ai_response_curve")


func _parse_property(
	object, _type, name, _hint_type, _hint_string, _usage_flags, _wide
):
	if object == null:
		return

	var properties_to_hide := ["min_value", "max_value"]

	if object.curve_type == UtilityAIResponseCurve.CurveType.BINARY:
		properties_to_hide += ["slope", "exponent"]
	elif object.curve_type == UtilityAIResponseCurve.CurveType.LINEAR:
		properties_to_hide += ["exponent"]
	elif object.curve_type == UtilityAIResponseCurve.CurveType.EXPONENTIAL:
		properties_to_hide += []
	elif object.curve_type == UtilityAIResponseCurve.CurveType.LOGISTIC:
		properties_to_hide += []
	elif object.curve_type == UtilityAIResponseCurve.CurveType.CUSTOM:
		properties_to_hide += ["exponent", "slope", "x_shift", "y_shift"]

	return name in properties_to_hide
```

## File: addons/utility_ai/plugin.gd
```
# Copyright (C) 2023 John Pennycook
# SPDX-License-Identifier: MIT
@tool
extends EditorPlugin


var response_curve_inspector = preload("res://addons/utility_ai/editor/response_curve_inspector.gd").new()


func _enter_tree():
	add_inspector_plugin(response_curve_inspector)


func _exit_tree():
	remove_inspector_plugin(response_curve_inspector)
```

## File: examples/agents/agent_example.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
extends Node


func _ready():
	var needs: AgentNeeds = $Agent.needs
	needs.food_changed.connect(%FoodBar._on_needs_changed)
	needs.fun_changed.connect(%FunBar._on_needs_changed)
	needs.energy_changed.connect(%EnergyBar._on_needs_changed)

	$Agent.state_changed.connect(%StateLabel._on_state_changed)
```

## File: examples/agents/agent_needs.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
class_name AgentNeeds
extends Resource


signal food_changed(value)
signal fun_changed(value)
signal energy_changed(value)


@export var food := 0.5 : set = _set_food
@export var fun := 0.5 : set = _set_fun
@export var energy := 0.5 : set = _set_energy


func _set_food(p_food: float) -> void:
	food = clamp(p_food, 0.0, 1.0)
	food_changed.emit(food)


func _set_fun(p_fun: float) -> void:
	fun = clamp(p_fun, 0.0, 1.0)
	fun_changed.emit(fun)


func _set_energy(p_energy: float) -> void:
	energy = clamp(p_energy, 0.0, 1.0)
	energy_changed.emit(energy)
```

## File: examples/agents/agent.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
class_name Agent
extends Node2D


signal state_changed(state)


enum State {
	NONE,
	EATING,
	SLEEPING,
	WATCHING_TV,
}


@export var needs: AgentNeeds
var state: State = State.EATING


var _time_until_next_decision: int = 1


@onready var _options: Array[UtilityAIOption] = [
	UtilityAIOption.new(
		preload("res://examples/agents/eat.tres"), needs, eat
	),
	UtilityAIOption.new(
		preload("res://examples/agents/sleep.tres"), needs, sleep
	),
	UtilityAIOption.new(
		preload("res://examples/agents/watch_tv.tres"), needs, watch_tv
	),
]


func eat():
	state = State.EATING
	_time_until_next_decision = 5
	state_changed.emit(state)


func sleep():
	state = State.SLEEPING
	_time_until_next_decision = 10
	state_changed.emit(state)


func watch_tv():
	state = State.WATCHING_TV
	_time_until_next_decision = 1
	state_changed.emit(state)


func _on_timer_timeout():
	# Adjust the agent's needs based on their state.
	# In a real project, this would be managed by something more sophisticated!
	if state == State.EATING:
		needs.food += 0.05
	else:
		needs.food -= 0.025

	if state == State.SLEEPING:
		needs.energy += 0.05
	else:
		needs.energy -= 0.025

	if state == State.WATCHING_TV:
		needs.fun += 0.05
	else:
		needs.fun -= 0.025

	# Check if the agent should change state.
	# Utility helps the agent decide what to do next, but the rules of the game
	# govern when those decisions should happen. In this example, each action
	# takes a certain amount of time to complete, but the agent will abandon
	# eating or sleeping when the associated needs bar is full.
	if (
		(state == State.SLEEPING and needs.energy == 1)
		or (state == State.EATING and needs.food == 1)
	):
		_time_until_next_decision = 0

	if _time_until_next_decision > 0:
		_time_until_next_decision -= 1
		return

	# Choose the action with the highest utility, and change state.
	var decision := UtilityAI.choose_highest(_options)
	decision.action.call()
```

## File: examples/agents/needs_observer.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
extends ProgressBar


func _on_needs_changed(p_value: float) -> void:
	value = p_value
```

## File: examples/agents/state_observer.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
extends Label


func _on_state_changed(state: Agent.State) -> void:
	match state:
		Agent.State.EATING:
			text = "Eat"
		Agent.State.SLEEPING:
			text = "Sleep"
		Agent.State.WATCHING_TV:
			text = "Watch TV"
```

## File: examples/utility_context.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
class_name UtilityContext
extends Resource

## A simple [Dictionary] wrapper suitable for use as a decision context.
##
## This class is a simple example of one way to create a [Resource] that can
## be used as a decision context for the UtilityAI plugin.


## Stores a mapping from input keys to input values.
@export var data: Dictionary = {}


func _init(p_data = null):
	data = p_data


func _get(property: StringName) -> Variant:

	if property == "data":
		return null

	if not data.has(property):
		push_error("Key %s does not exist in UtilityContext." % [property])
		return 0

	return data[property]


func _set(property: StringName, value: Variant) -> bool:

	if property == "data":
		return false

	if not data.has(property):
		push_warning("Key %s did not previously exist in UtilityContext." % [property])

	data[property] = value
	return true
```

## File: tests/test_aggregation.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
extends GutTest


func test_aggregation():
	var consideration1 := UtilityAIConsideration.new(
		"hp",
		true,
		UtilityAIResponseCurve.new(UtilityAIResponseCurve.CurveType.EXPONENTIAL)
	)
	var consideration2 := UtilityAIConsideration.new(
		"mp",
		false,
		UtilityAIResponseCurve.new(UtilityAIResponseCurve.CurveType.LINEAR)
	)
	var action := UtilityAIBehavior.new(
		"heal",
		UtilityAIBehavior.AggregationType.PRODUCT,
		[consideration1, consideration2]
	)
	var context := {
		"hp": 0.5,
		"mp": 0.5,
	}
	var score := action.evaluate(context)
	assert_true(is_equal_approx(score, pow(0.5, 2) * 0.5))
```

## File: tests/test_response_curve.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
extends GutTest

# Lists of curve parameters to test.
# Prepared by _ready() before calling any tests.
var binary_params = []
var linear_params = []
var exponential_params = []
var logistic_params = []

# Configure the number of tests.
# Remember that the number of combinations here grows very quickly...
const nx := 10
const ny := 10
const ns := 5
const ne := 5


func _ready():
	var binary_values := []
	var linear_values := []
	var exponential_values = []

	for i in range(0, nx + 1):
		var xs := -1.0 + i * (2.0 / nx)
		for j in range(0, ny + 1):
			var ys := -1.0 + j * (2.0 / ny)
			binary_values.append([xs, ys])
			for k in range(1, ns):
				var slope := k
				linear_values.append([xs, ys, slope])
				for m in range(1, ne):
					var exponent := m
					exponential_values.append([xs, ys, slope, exponent])

	binary_params = (
		ParameterFactory
		. named_parameters(
			["xs", "ys"],
			binary_values,
		)
	)

	linear_params = (
		ParameterFactory
		. named_parameters(
			["xs", "ys", "slope"],
			linear_values,
		)
	)

	exponential_params = (
		ParameterFactory
		. named_parameters(
			["xs", "ys", "slope", "exp"],
			exponential_values,
		)
	)

	logistic_params = exponential_params


func valid_response_curve(
	curve: UtilityAIResponseCurve, function: Callable
) -> bool:
	const nvalues := 10
	var step = 1.0 / float(nvalues)
	for i in range(0, nvalues):
		var x := float(i * step)
		var utility := curve.evaluate(x)
		if not is_equal_approx(utility, function.call(x)):
			return false
	return true


func test_binary_response_curve(params = use_parameters(binary_params)) -> void:
	var x_shift: float = params.xs
	var y_shift: float = params.ys
	var args := {
		"x_shift": x_shift,
		"y_shift": y_shift,
	}
	var curve := UtilityAIResponseCurve.new(
		UtilityAIResponseCurve.CurveType.BINARY, args
	)
	var binary = func(x: float) -> float:
		return UtilityAI.sample_binary(x, x_shift, y_shift)
	assert_true(valid_response_curve(curve, binary))


func test_linear_response_curve(params = use_parameters(linear_params)) -> void:
	var x_shift: float = params.xs
	var y_shift: float = params.ys
	var slope: int = params.slope
	var args := {
		"x_shift": x_shift,
		"y_shift": y_shift,
		"slope": slope,
	}
	var curve := UtilityAIResponseCurve.new(
		UtilityAIResponseCurve.CurveType.LINEAR, args
	)
	var linear = func(x: float) -> float:
		return UtilityAI.sample_linear(x, x_shift, y_shift, slope)
	assert_true(valid_response_curve(curve, linear))


func test_exponential_response_curve(
	params = use_parameters(exponential_params)
) -> void:
	var x_shift: float = params.xs
	var y_shift: float = params.ys
	var slope: int = params.slope
	var exponent: int = params.exp
	var args := {
		"x_shift": x_shift,
		"y_shift": y_shift,
		"slope": slope,
		"exponent": exponent,
	}
	var curve := UtilityAIResponseCurve.new(
		UtilityAIResponseCurve.CurveType.EXPONENTIAL, args
	)
	var exponential = func(x: float) -> float:
		return UtilityAI.sample_exponential(x, x_shift, y_shift, slope, exponent)
	assert_true(valid_response_curve(curve, exponential))


func test_logistic_response_curve(
	params = use_parameters(logistic_params)
) -> void:
	var x_shift: float = params.xs
	var y_shift: float = params.ys
	var slope: int = params.slope
	var exponent: int = params.exp
	var args := {
		"x_shift": x_shift,
		"y_shift": y_shift,
		"slope": slope,
		"exponent": exponent,
	}
	var curve := UtilityAIResponseCurve.new(
		UtilityAIResponseCurve.CurveType.LOGISTIC, args
	)
	var logistic = func(x: float) -> float:
		return UtilityAI.sample_logistic(x, x_shift, y_shift, slope, exponent)
	assert_true(valid_response_curve(curve, logistic))


func test_custom_response_curve() -> void:
	var custom_curve := Curve.new()
	custom_curve.add_point(
		Vector2(0.0, 0.0), 0, 2, Curve.TANGENT_FREE, Curve.TANGENT_LINEAR
	)
	custom_curve.add_point(
		Vector2(0.5, 1.0), 2, 0, Curve.TANGENT_LINEAR, Curve.TANGENT_LINEAR
	)
	custom_curve.add_point(
		Vector2(1.0, 1.0), 0, 0, Curve.TANGENT_LINEAR, Curve.TANGENT_FREE
	)
	var custom_function = func(x: float) -> float:
		if x < 0.5:
			return 2 * x
		else:
			return 1

	var curve := UtilityAIResponseCurve.new(
		UtilityAIResponseCurve.CurveType.CUSTOM, custom_curve
	)
	assert_true(valid_response_curve(curve, custom_function))
```

## File: tests/test_selection.gd
```
# Copyright (c) 2023 John Pennycook
# SPDX-License-Identifier: 0BSD
extends GutTest


func test_selection():
	var context := {
		"hp": 0.1,
		"mp": 1.0,
	}
	var Heal := preload("res://tests/behaviors/heal.tres")
	var Escape := preload("res://tests/behaviors/escape.tres")
	var options: Array[UtilityAIOption] = [
		UtilityAIOption.new(Heal, context),
		UtilityAIOption.new(Escape, context),
	]
	var decision := UtilityAI.choose_highest(options)
	assert_true(decision.behavior.name == "heal")
```
