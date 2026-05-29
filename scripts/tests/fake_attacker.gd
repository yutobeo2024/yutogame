extends Node
## Kẻ tấn công giả cho test parry — chỉ cần có on_parried().
var parried := false
func on_parried() -> void:
	parried = true
