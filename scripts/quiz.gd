class_name QuizMM
## Generation des questions de la table de 6 : une bonne reponse, deux mauvaises.


static func generate(niveau: Dictionary) -> Dictionary:
	var min_mult: int = niveau["min"]
	var max_mult: int = niveau["max"]
	var mult := randi_range(min_mult, max_mult)
	var answer := 6 * mult

	var wrong := {}
	var offsets := [6, -6, 1, -1, 10, -10, 12, -12]
	while wrong.size() < 2:
		var off: int = offsets[randi() % offsets.size()]
		var w := answer + off
		if w > 0 and w != answer:
			wrong[w] = true

	var answers: Array[int] = [answer]
	for w in wrong.keys():
		answers.append(w)
	answers.shuffle()
	return {"mult": mult, "answer": answer, "answers": answers}
