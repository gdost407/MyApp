<script>
let chartsPromise

function loadCharts() {
    chartsPromise ??= new Promise((resolve, reject) => {
        const script = document.createElement('script')
        script.src = 'https://www.gstatic.com/charts/loader.js'
        const timeout = window.setTimeout(() => reject(new Error('Google Charts timed out')), 15000)
        script.onload = async () => {
            try {
                await window.google.charts.load('current', { packages: ['corechart'], language: 'en-IN' })
                resolve(window.google.visualization)
            } catch (error) {
                reject(error)
            } finally {
                window.clearTimeout(timeout)
            }
        }
        script.onerror = () => {
            window.clearTimeout(timeout)
            reject(new Error('Google Charts could not load'))
        }
        document.head.append(script)
    })
    return chartsPromise
}
</script>

<script setup>
import { onBeforeUnmount, onMounted, ref, watch } from 'vue'

const props = defineProps({
    rows: { type: Array, required: true },
    label: { type: String, required: true },
    format: { type: Function, required: true },
    donut: Boolean,
    line: Boolean,
    lineAxis: { type: String, default: 'Day of month' },
})
const host = ref(null)
const unavailable = ref(false)
let visualization
let chart
let observer

function draw() {
    if (!host.value || !chart || !host.value.clientWidth) return
    const data = visualization.arrayToDataTable([
        [props.donut ? 'Particular' : props.line ? props.lineAxis : 'Month', 'Expenses'],
        ...props.rows.map(([label, amount]) => [label, { v: amount, f: props.format(amount) }]),
    ])
    const options = props.donut
        ? {
            pieHole: .48,
            pieSliceText: 'none',
            sliceVisibilityThreshold: 0,
            legend: { position: 'right' },
            chartArea: { width: '95%', height: '87%' },
            colors: ['#6900c7', '#0061f2', '#00ac69', '#f4a100', '#e81500', '#00cfd5', '#e30059', '#f76400'],
        }
        : {
            legend: { position: 'none' },
            colors: ['#5800e8'],
            chartArea: { left: 58, right: 12, top: 12, bottom: 35 },
            vAxis: { minValue: 0, format: 'short' },
            ...(props.line ? { pointSize: 3, hAxis: { showTextEvery: props.rows.length > 12 ? 5 : 1, title: props.lineAxis }, chartArea: { left: 58, right: 18, top: 12, bottom: 56 } } : {}),
        }
    chart.draw(data, { ...options, fontName: 'Oleo Script' })
}

onMounted(async () => {
    try {
        visualization = await loadCharts()
        if (!host.value) return
        const Chart = props.donut ? visualization.PieChart : props.line ? visualization.LineChart : visualization.ColumnChart
        chart = new Chart(host.value)
        observer = new ResizeObserver(draw)
        observer.observe(host.value)
        draw()
    } catch {
        unavailable.value = true
    }
})

watch(() => props.rows, draw, { flush: 'post' })

onBeforeUnmount(() => {
    observer?.disconnect()
    chart?.clearChart()
})
</script>

<template>
    <div v-if="!unavailable" ref="host" class="dashboard-chart" :aria-label="label"></div>
    <div v-else>
        <p class="text-muted">Google Charts is unavailable.</p>
        <ul class="list-unstyled mb-0" :aria-label="label">
            <li v-for="([name, amount], index) in rows" :key="index">{{ name }} · {{ format(amount) }}</li>
        </ul>
    </div>
</template>
