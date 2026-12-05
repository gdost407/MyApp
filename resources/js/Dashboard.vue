<script setup>
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import GoogleExpenseChart from './GoogleExpenseChart.vue'

const props = defineProps({
    calendarMonth: String,
    days: Array,
    firstWeekday: Number,
    today: String,
    upcoming: Array,
    monthEvents: Array,
    spending: Number,
    limit: Number,
    trend: Array,
    breakdown: Array,
    summaries: Array,
    pageUrls: Object,
    format: Function,
    dateName: Function,
})
const emit = defineEmits(['change-month', 'create', 'view-event', 'navigate'])
const activeDate = ref(null)
const placement = ref('bottom')
let dateTrigger = null
const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
const actions = ['Event', 'ToDo', 'Birthday', 'Anniversary', 'Credit', 'Debit']
const eventColors = { Event: 'blue', ToDo: 'yellow', Birthday: 'green', Anniversary: 'purple' }
const monthTitle = computed(() => props.dateName(props.calendarMonth + '-01', { month: 'long', year: 'numeric' }))
const percent = computed(() => props.limit > 0 ? Math.round(100 * props.spending / props.limit) : 0)
const progress = computed(() => Math.max(0, Math.min(percent.value, 100)))
const progressColor = computed(() => {
    if (percent.value > 98) return 'bg-danger'
    if (percent.value > 80) return 'bg-warning'
    if (percent.value > 60) return 'bg-info'
    return percent.value > 0 ? 'bg-success' : 'bg-primary'
})
const monthlyChartRows = computed(() => props.trend.map(item => [item.label.slice(0, 3), item.amount]))
const particularChartRows = computed(() => props.breakdown
    .filter(item => item.amount > 0)
    .map(item => [item.name || 'Other', item.amount]))
const browsingMonth = ref(props.calendarMonth !== props.today.slice(0, 7))
const timeline = computed(() => browsingMonth.value ? props.monthEvents : props.upcoming)
const emptyCalendarImage = 'https://media.istockphoto.com/id/1304870386/vector/planning-schedule-business-event-and-calendar-concept-people-with-schedule-pen-and-notes.jpg?s=612x612&w=0&k=20&c=KFN0SB9IB6bShsNHJLH69t2biCZ3BYYDn-O69KvKdNc='

watch(() => props.calendarMonth, closeDate)
onMounted(() => {
    document.addEventListener('pointerdown', dismissOutside)
    window.addEventListener('resize', positionPopover)
    window.addEventListener('scroll', positionPopover, true)
})
onBeforeUnmount(() => {
    document.removeEventListener('pointerdown', dismissOutside)
    window.removeEventListener('resize', positionPopover)
    window.removeEventListener('scroll', positionPopover, true)
})

function changeMonth(offset) {
    browsingMonth.value = true
    emit('change-month', offset)
}

function dateClass(day) {
    if (day.date === props.today) return 'text-danger fw-bold'
    const color = eventColors[day.entries[0]?.type]
    return color ? `text-${color} fw-bold text-decoration-underline` : 'text-black'
}

function popoverTitle(date) {
    return props.dateName(date, { month: 'long' }) + ' ' + date.slice(8) + ',' + date.slice(0, 4)
}

function daysForWeek(week) {
    return weekdays.map((_, column) => props.days[(week - 1) * 7 + column - props.firstWeekday])
}

function positionPopover() {
    const panel = document.getElementById('dashboard-day-actions')
    if (!dateTrigger || !panel) return

    const anchor = dateTrigger.getBoundingClientRect()
    const margin = 8
    const viewportWidth = document.documentElement.clientWidth
    const viewportHeight = document.documentElement.clientHeight
    const center = anchor.left + anchor.width / 2
    const left = Math.max(margin, Math.min(center - panel.offsetWidth / 2, viewportWidth - panel.offsetWidth - margin))
    const spaceBelow = viewportHeight - anchor.bottom - margin * 2
    const spaceAbove = anchor.top - margin * 2
    panel.style.maxHeight = ''
    const openAbove = panel.offsetHeight > spaceBelow && spaceAbove > spaceBelow
    placement.value = openAbove ? 'top' : 'bottom'
    panel.style.maxHeight = Math.max(0, openAbove ? spaceAbove : spaceBelow) + 'px'
    panel.style.left = left + 'px'
    panel.style.top = (openAbove ? anchor.top - panel.offsetHeight - margin : anchor.bottom + margin) + 'px'
    panel.style.setProperty('--calendar-arrow-left', Math.max(10, Math.min(center - left, panel.offsetWidth - 10)) + 'px')
    panel.style.visibility = 'visible'
}

async function toggleDate(date, event) {
    if (activeDate.value === date) {
        closeDate()
        return
    }
    dateTrigger = event.currentTarget
    activeDate.value = date
    await nextTick()
    positionPopover()
}

function dismissOutside(event) {
    if (!dateTrigger?.parentElement.contains(event.target)) closeDate()
}

function handleDateFocus(event) {
    if (event.relatedTarget && !event.currentTarget.contains(event.relatedTarget)) closeDate()
}

function closeDate() {
    activeDate.value = null
    dateTrigger = null
}

function closeDateWithEscape() {
    dateTrigger?.focus()
    closeDate()
}

function create(type, date) {
    closeDate()
    emit('create', type, date)
}
</script>

<template>
    <section class="card mb-4">
        <div class="card-body h-100 p-3">
            <div class="row">
                <div class="col-md-5 mb-2">
                    <h2 class="h4">
                        {{ monthTitle }}
                        <span class="float-end d-inline-flex gap-1">
                            <button type="button" class="btn btn-sm btn-outline-purple py-1" aria-label="Previous month" @click="changeMonth(-1)">&lt;&lt;</button>
                            <button type="button" class="btn btn-sm btn-outline-purple py-1" aria-label="Next month" @click="changeMonth(1)">&gt;&gt;</button>
                        </span>
                    </h2>
                    <table class="dashboard-calendar w-100 text-center" :aria-label="monthTitle">
                        <thead>
                            <tr><th v-for="day in weekdays" :key="day" class="py-2" scope="col" :aria-label="day">{{ day[0] }}</th></tr>
                        </thead>
                        <tbody>
                            <tr v-for="week in Math.ceil((firstWeekday + days.length) / 7)" :key="week">
                                <td v-for="(day, column) in daysForWeek(week)" :key="column" class="py-2" :class="day && dateClass(day)">
                                    <div v-if="day" class="dashboard-date" @focusout="handleDateFocus" @keydown.esc.stop.prevent="closeDateWithEscape">
                                        <button type="button" class="dashboard-date-button"
                                            :aria-label="dateName(day.date, { dateStyle: 'full' })"
                                            :aria-expanded="activeDate === day.date"
                                            :aria-controls="activeDate === day.date ? 'dashboard-day-actions' : undefined"
                                            :aria-current="day.date === today ? 'date' : undefined"
                                            @click="toggleDate(day.date, $event)">
                                            {{ day.date.slice(8) }}
                                        </button>
                                        <div v-if="activeDate === day.date" id="dashboard-day-actions" class="dashboard-date-popover popover show text-start" :class="'bs-popover-' + placement" role="group" aria-labelledby="dashboard-day-title">
                                            <div class="popover-arrow" aria-hidden="true"></div>
                                            <div id="dashboard-day-title" class="popover-header">{{ popoverTitle(day.date) }}</div>
                                            <div class="popover-body">
                                                <ul class="mb-0">
                                                    <li v-for="type in actions" :key="type">
                                                        <button type="button" class="dashboard-calendar-link nav-link" @click="create(type, day.date)">{{ type }}</button>
                                                    </li>
                                                </ul>
                                            </div>
                                        </div>
                                    </div>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
                <div class="col-md-7 mb-2">
                    <div class="card-body px-0">
                        <div class="timeline timeline-xs" :aria-label="browsingMonth ? monthTitle + ' events' : 'Upcoming events'">
                            <div v-for="event in timeline" :key="event.id" class="timeline-item">
                                <div class="timeline-item-marker">
                                    <div class="timeline-item-marker-text">{{ dateName(event.next, { day: '2-digit', month: 'short' }) }}</div>
                                    <div class="timeline-item-marker-indicator" :class="'bg-' + eventColors[event.type]"></div>
                                </div>
                                <div class="timeline-item-content">
                                    {{ event.type }}!
                                    <button v-if="event.editable" type="button" class="dashboard-calendar-link fw-bold text-dark" @click="emit('view-event', event)">{{ event.title || event.type }}</button>
                                    <span v-else class="fw-bold text-dark">{{ event.title || event.type }}</span>
                                    <template v-if="event.description"> {{ event.description }}.</template>
                                </div>
                            </div>
                            <div v-if="!timeline.length" class="text-center">
                                <img :src="emptyCalendarImage" class="dashboard-calendar-empty" alt="No events">
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <section class="card card-progress mb-4">
        <h2 class="h6 card-header text-dark mb-0">
            <span v-if="limit > 0">You used <strong>{{ percent }}%</strong> of your Monthly Expense Limit.</span>
            <span v-else>Monthly Expense Limit is unset.</span>
        </h2>
        <div class="progress rounded-0" role="progressbar" aria-label="Monthly expense limit used" :aria-valuenow="progress" :aria-valuetext="format(spending) + (limit > 0 ? ' of ' + format(limit) : ' spent, no limit set')" aria-valuemin="0" aria-valuemax="100">
            <div class="progress-bar" :class="progressColor" :style="{ width: progress + '%' }"></div>
        </div>
    </section>

    <div class="row">
        <div class="col-lg-6 mb-4">
            <section class="card h-100">
                <h2 class="h6 card-header mb-0">Monthly Expense</h2>
                <div class="card-body">
                    <GoogleExpenseChart :rows="monthlyChartRows" :format="format" label="Spending over the last six months" />
                </div>
            </section>
        </div>
        <div class="col-lg-6 mb-4">
            <section class="card h-100">
                <h2 class="h6 card-header mb-0">Particular Expense</h2>
                <div class="card-body">
                    <p v-if="!particularChartRows.length" class="text-muted mb-0">No expenses this year.</p>
                    <GoogleExpenseChart v-else :rows="particularChartRows" :format="format" label="Current year expenses by particular" donut />
                </div>
            </section>
        </div>
    </div>

    <div class="row">
        <div v-for="card in summaries" :key="card.tab" class="col-sm-6 col-xl-3 mb-4">
            <section class="card text-white h-100" :class="card.color">
                <div class="card-body">
                    <h2 class="text-white-75 small mb-1">{{ card.title }}</h2>
                    <div class="text-lg fw-bold">{{ card.value }}</div>
                </div>
                <div class="card-footer d-flex align-items-center justify-content-between small">
                    <a :href="pageUrls[card.tab]" class="text-white stretched-link" @click="emit('navigate', card.tab, $event)">{{ card.link }}</a>
                    <span aria-hidden="true">›</span>
                </div>
            </section>
        </div>
    </div>
</template>
