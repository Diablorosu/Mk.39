; the same questions to the AI's map of the field (Vision.ahk): flowers, paths, walls and fences look different to it, colours alone often can't tell
class EdgeLook extends GroundLook {
	static Beyond(view, right, ahead) {
		spot := this.Spot(right, ahead, view.width, view.height)
		return this.Seen(view, spot) && dm_Vision.Field(spot, view) < -0.3 || GroundLook.Beyond(view, right, ahead)
	}
	static Edge(view, &right, &ahead) => super.Edge(view, &right, &ahead) || GroundLook.Edge(view, &right, &ahead)
	static Kind(view, place) => this.Seen(view, place) ? ((sure := dm_Vision.Field(place, view)) > 0.5) - (sure < -0.5) : 0
	static Seen(view, spot) => spot.x > spot.size && spot.x < view.width - spot.size && spot.y > 0.12 * view.height && spot.y < 0.855 * view.height
}
