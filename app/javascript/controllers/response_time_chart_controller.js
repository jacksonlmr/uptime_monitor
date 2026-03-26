import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slider", "sliderLabel"]
  static values  = {
    allResults: Array,
    endTime:    Number,
    chartId:    String
  }

  connect() {
    this.endTimeMs = this.hasEndTimeValue ? this.endTimeValue : Date.now()
  }

  sliderChanged() {
    const hours = parseInt(this.sliderTarget.value, 10)
    this.sliderLabelTarget.textContent = `${hours}h`
    this.updateChart(hours)
  }

  updateChart(hours) {
    const windowStart = this.endTimeMs - hours * 3600 * 1000
    const filtered = this.allResultsValue
      .filter(([t]) => t >= windowStart && t <= this.endTimeMs)
      .map(([t, ms]) => [new Date(t), ms])

    const chart = window.Chartkick?.charts[this.chartIdValue]
    if (chart) chart.updateData(filtered)
  }
}
