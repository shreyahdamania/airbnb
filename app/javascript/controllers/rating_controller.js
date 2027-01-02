import { Controller } from "@hotwired/stimulus"

const FILLED_CLASS = "fill-amber-300"
const EMPTY_CLASS = "fill-gray-300"

export default class extends Controller {
  static targets = [ "star", "input" ]

  connect() {
    this.paint(Number(this.inputTarget.value) || 0)
  }

  select({ params }) {
    const rating = Number(params.value)
    if (!Number.isInteger(rating) || rating < 1) return

    this.inputTarget.value = rating
    this.paint(rating)
  }

  paint(rating) {
    this.starTargets.forEach((star, index) => {
      const filled = index < rating
      star.classList.toggle(FILLED_CLASS, filled)
      star.classList.toggle(EMPTY_CLASS, !filled)
    })
  }
}
