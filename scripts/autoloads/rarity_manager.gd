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
	Rarity.RARE: Color.BLUE,
	Rarity.EPIC: Color.PURPLE
}
