# RarityManager autoload
extends Node

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC
}

const RARITY_COLORS: Dictionary[Rarity, Color] = {
	Rarity.COMMON: Color.GRAY,
	Rarity.UNCOMMON: Color.GREEN,
	Rarity.RARE: Color(0.0, 0.5, 1.0, 1.0),
	Rarity.EPIC: Color(1.0, 0.0, 1.0, 1.0)
}
