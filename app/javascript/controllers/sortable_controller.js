import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item"]
  static values = { offset: Number, default: 0 }

  connect() {
    this.draggedItem = null
  }

  dragStart(event) {
    this.draggedItem = event.currentTarget
    event.dataTransfer.effectAllowed = "move"
    event.dataTransfer.setData("text/plain", this.draggedItem.dataset.taskId)
    this.draggedItem.querySelector(".task").classList.add("task--dragging")
  }

  dragEnd() {
    this.draggedItem?.querySelector(".task")?.classList.remove("task--dragging")
    this.draggedItem = null
  }

  dragOver(event) {
    event.preventDefault()
    event.dataTransfer.dropEffect = "move"
  }

  drop(event) {
    event.preventDefault()

    const target = event.currentTarget
    if (!this.draggedItem || target === this.draggedItem) return

    const items = this.itemTargets
    const targetIndex = items.indexOf(target)
    const draggedIndex = items.indexOf(this.draggedItem)
    const insertBefore = event.clientY < target.getBoundingClientRect().top + target.offsetHeight / 2
    const position = targetIndex + (insertBefore || draggedIndex > targetIndex ? 0 : 1)

    if (position === draggedIndex || position === draggedIndex + 1) return

    this.element.insertBefore(
      this.draggedItem,
      position < items.length ? items[position] : null
    )
    const pagePosition = position > draggedIndex ? position - 1 : position
    this.persistPosition(this.draggedItem, this.offsetValue + pagePosition + 1)
  }

  async persistPosition(item, position) {
    const response = await fetch(item.dataset.moveUrl, {
      method: "PATCH",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content
      },
      body: JSON.stringify({ position })
    })

    if (!response.ok) {
      throw new Error(`Unable to move task (${response.status})`)
    }
  }
}
