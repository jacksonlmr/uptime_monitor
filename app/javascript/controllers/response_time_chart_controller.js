import { Controller } from "@hotwired/stimulus"
import { Chart } from "chart.js"

export default class extends Controller {
  static targets = ["canvas", "slider", "sliderLabel"]
  static values  = {
    pingResults: Array,
    endTime:     Number
  }

  connect() {
    this.endTimeMs = this.hasEndTimeValue ? this.endTimeValue : Date.now()
    this.chart = null
    this.buildChart(parseInt(this.sliderTarget.value, 10))
  }

  disconnect() {
    if (this.chart) {
      this.chart.destroy()
      this.chart = null
    }
  }

  sliderChanged() {
    const hours = parseInt(this.sliderTarget.value, 10)
    this.sliderLabelTarget.textContent = `${hours}h`
    this.buildChart(hours)
  }

  buildChart(hours) {
    const windowStart = this.endTimeMs - hours * 3600 * 1000
    const data = this.pingResultsValue.filter(p => p.t >= windowStart && p.t <= this.endTimeMs)

    const labels      = data.map(p => p.t)
    const values      = data.map(p => p.ms)
    const pointColors = data.map(p => p.up ? "rgba(34,197,94,0.8)" : "rgba(239,68,68,0.8)")

    if (this.chart) {
      this.chart.data.labels = labels
      this.chart.data.datasets[0].data = values
      this.chart.data.datasets[0].pointBackgroundColor = pointColors
      this.chart.options.scales.x.min = windowStart
      this.chart.options.scales.x.max = this.endTimeMs
      this.chart.update()
      return
    }

    this.chart = new Chart(this.canvasTarget, {
      type: "line",
      data: {
        labels,
        datasets: [{
          label: "Response time (ms)",
          data: values,
          borderColor: "rgba(59,130,246,0.9)",
          backgroundColor: "rgba(59,130,246,0.1)",
          pointBackgroundColor: pointColors,
          pointRadius: 3,
          tension: 0.2,
          fill: true
        }]
      },
      options: {
        animation: false,
        responsive: true,
        maintainAspectRatio: true,
        scales: {
          x: {
            type: "linear",
            min: windowStart,
            max: this.endTimeMs,
            ticks: {
              maxTicksLimit: 8,
              callback: (value) => new Date(value).toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" })
            },
            title: { display: true, text: "Time" }
          },
          y: {
            beginAtZero: true,
            title: { display: true, text: "Latency (ms)" }
          }
        },
        plugins: {
          legend: { display: false },
          tooltip: {
            callbacks: {
              title: (items) => new Date(items[0].parsed.x).toLocaleTimeString(),
              label: (item)  => `${item.parsed.y.toFixed(1)} ms`
            }
          }
        }
      }
    })
  }
}
