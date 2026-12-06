<script setup>
import { computed, nextTick, ref, onMounted, onBeforeUnmount } from 'vue'
import Dashboard from './Dashboard.vue'
import GoogleExpenseChart from './GoogleExpenseChart.vue'

const api = document.querySelector('meta[name="workspace-url"]').content
const token = document.querySelector('meta[name="csrf-token"]').content
const pushKey = document.querySelector('meta[name="web-push-public-key"]').content
const canSubscribeToPush = Boolean(pushKey && window.isSecureContext && 'PushManager' in window && 'Notification' in window && 'serviceWorker' in navigator)
const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date())
const money = new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', minimumFractionDigits: 0, maximumFractionDigits: 2 })
const format = n => money.format(n)
const logo = document.querySelector('meta[name="ci3-logo"]').content
const defaultAvatar = document.querySelector('meta[name="ci3-avatar"]').content
const ledgerTabs = {
    Monthly: 'Monthly Earnings',
    Annual: 'Annual Earnings',
    'Account balances': 'Account Balance',
    'Karaz Hishob': 'Karaz Hishob',
}
const pageUrls = JSON.parse(document.querySelector('meta[name="workspace-pages"]').content)
function pageFromLocation() {
    const path = window.location.pathname.replace(/\/$/, '')
    return Object.keys(pageUrls).find(name => new URL(pageUrls[name]).pathname === path) || 'Dashboard'
}
const tab = ref(pageFromLocation())
const sidebarToggled = ref(false)
const mobileQuickAdd = ref(null)
const transactionsExpanded = ref(true)
const showPassword = ref(false)
const user = ref(null)
const rows = ref([])
const events = ref([])
const ready = ref(false)
const busy = ref(false)
const error = ref('')
const showLedgerImport = ref(false)
const ledgerImportFile = ref(null)
const ledgerImportPreview = ref(null)
const notice = ref('')
const registering = ref(false)
const credentials = ref({})
const profile = ref({})
const passwords = ref({})
const year = ref(Number(today.slice(0, 4)))
const month = ref(Number(today.slice(5, 7)))
const accountYear = ref(year.value)
const accountMonth = ref(month.value)
const isAccountReport = computed(() => tab.value === 'Account balances')
const accountYears = computed(() => [...new Set([Number(today.slice(0, 4)), ...rows.value.map(row => Number(row.date.slice(0, 4)))])].sort((a, b) => b - a))
const reportYear = computed(() => isAccountReport.value ? accountYear.value : year.value)
const reportMonth = computed(() => isAccountReport.value ? accountMonth.value : month.value)
const earningsBank = ref('')
const earningsParticular = ref('')
const isTransactionReport = computed(() => ['Monthly', 'Annual', 'Account balances'].includes(tab.value))
const calendarMonth = ref(today.slice(0, 7))
const isLoanReport = computed(() => tab.value === 'Karaz Hishob')
const loanPerson = ref('')
const loanBank = ref('')
const eventType = ref('')
const eventListDate = ref('')
const eventCardBackgrounds = {
    Birthday: 'linear-gradient(135deg, #0061f2 0%, rgba(105, 0, 199, 0.8) 100%)',
    Anniversary: 'linear-gradient(135deg, #f76400 0%, rgba(244, 161, 0, 0.8) 100%)',
    Event: 'linear-gradient(135deg, #00ac69 0%, rgba(0, 186, 148, 0.8) 100%)',
    ToDo: 'linear-gradient(135deg, #6900c7 0%, rgba(88, 0, 232, 0.8) 100%)',
}
const editor = ref(null)
const editorPanel = ref(null)
const photoVersion = ref(0)
const avatar = computed(() => user.value?.profile ? api + '/photo?v=' + photoVersion.value : defaultAvatar)
const eventTypes = ['Birthday', 'Anniversary', 'Event', 'ToDo']
const dateName = (date, options) => new Date(date + 'T00:00:00').toLocaleDateString('en-IN', options)
const months = Array.from({ length: 12 }, (_, i) => dateName('2000-' + String(i + 1).padStart(2, '0') + '-01', { month: 'long' }))
const categories = computed(() => [...new Set(['Other', ...rows.value.map(row => row.perticular_type)])].sort())
const accounts = computed(() => [...new Set(['Wallet', 'SBI', 'BOI', 'BOM', 'Kotal 811', 'HDFC', 'Axis', 'ICICI', ...rows.value.map(row => row.bank)])])
const people = computed(() => [...new Set(rows.value.map(row => row.karaz_user).filter(Boolean))])

async function request(path, method = 'GET', data) {
    const headers = { Accept: 'application/json', 'X-CSRF-TOKEN': token }
    if (data && !(data instanceof FormData)) headers['Content-Type'] = 'application/json'
    const response = await fetch(api + '/' + path, {
        method, headers, body: data instanceof FormData ? data : JSON.stringify(data),
    })
    if (response.status === 204) return
    if (response.status === 401) {
        user.value = null
        rows.value = []
        events.value = []
        if (path === 'data') return
    }
    const result = await response.json().catch(() => ({}))
    if (!response.ok) {
        const messages = Object.values(result.errors || {}).flat()
        throw new Error(messages.join(' ') || (response.status === 419 ? 'Session expired. Refresh the page and try again.' : result.message || 'The request could not be completed.'))
    }
    return result
}

async function load() {
    const data = await request('data')
    if (!data) return
    user.value = data.user
    profile.value = { ...data.user }
    rows.value = data.transactions
    events.value = data.events
}

async function run(action, message = '') {
    if (busy.value) return
    busy.value = true
    error.value = ''
    notice.value = ''
    try {
        await action()
        if (message) notice.value = message
    } catch (failure) {
        error.value = failure.message
    } finally {
        busy.value = false
    }
}

onMounted(async () => {
    window.addEventListener('popstate', restorePage)
    await run(load)
    ready.value = true
})

onBeforeUnmount(() => window.removeEventListener('popstate', restorePage))

function restorePage() {
    selectPage(pageFromLocation())
}

function navigate(name, event) {
    if (event && (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey)) return
    event?.preventDefault()
    const url = pageUrls[name]
    if (window.location.pathname !== new URL(url).pathname) window.history.pushState(null, '', url)
    selectPage(name)
}

function closeMobileQuickAdd(restoreFocus = false) {
    const menu = mobileQuickAdd.value
    if (!menu?.open) return
    menu.open = false
    if (restoreFocus) menu.querySelector('summary')?.focus()
}

function selectPage(name) {
    closeMobileQuickAdd()
    closeLedgerImport()
    tab.value = name
    if (window.matchMedia('(max-width: 991.98px)').matches) sidebarToggled.value = false
    if (name === 'Monthly' && !month.value) month.value = Number(today.slice(5, 7))
    editor.value = null
    error.value = ''
    notice.value = ''
}

function authenticate() {
    run(async () => {
        await request(registering.value ? 'register' : 'login', 'POST', credentials.value)
        window.location.reload()
    })
}

function enableCalendarPush() {
    run(async () => {
        if (await Notification.requestPermission() !== 'granted') {
            throw new Error('Allow notifications in your browser settings to enable reminders.')
        }

        const workerUrl = document.querySelector('meta[name="service-worker-url"]').content
        await navigator.serviceWorker.register(workerUrl)
        const registration = await navigator.serviceWorker.ready
        const publicKey = Uint8Array.from(atob(pushKey.replace(/-/g, '+').replace(/_/g, '/').padEnd(Math.ceil(pushKey.length / 4) * 4, '=')), char => char.charCodeAt(0))
        let subscription = await registration.pushManager.getSubscription()
        if (subscription && String(new Uint8Array(subscription.options.applicationServerKey)) !== String(publicKey)) {
            await request('push-subscription', 'DELETE', { endpoint: subscription.endpoint })
            await subscription.unsubscribe()
            subscription = null
        }
        subscription ??= await registration.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: publicKey })
        await request('push-subscription', 'POST', subscription.toJSON())
    }, 'Daily reminders enabled on this device.')
}

function disableCalendarPush() {
    run(async () => {
        const registration = await navigator.serviceWorker.getRegistration()
        const subscription = await registration?.pushManager.getSubscription()
        if (subscription) {
            await request('push-subscription', 'DELETE', { endpoint: subscription.endpoint })
            await subscription.unsubscribe()
        }
    }, 'Daily reminders disabled on this device.')
}

function signOut() {
    run(async () => {
        await request('logout', 'POST')
        window.location.reload()
    })
}

function openBankTransfer(transferId = null) {
    let values = { from_bank: '', to_bank: '', amount: '', date: today }
    if (transferId) {
        const entries = rows.value.filter(row => row.transfer_id === transferId)
        const debit = entries.find(row => row.type === 'Debit')
        const credit = entries.find(row => row.type === 'Credit')
        if (!debit || !credit) {
            error.value = 'Both transfer entries are needed. Refresh the ledger and try again.'
            return
        }
        values = { id: transferId, from_bank: debit.bank, to_bank: credit.bank, amount: debit.amount, date: debit.date }
    } else {
        const bytes = crypto.getRandomValues(new Uint8Array(16))
        bytes[6] = (bytes[6] & 15) | 64
        bytes[8] = (bytes[8] & 63) | 128
        const hex = [...bytes].map(value => value.toString(16).padStart(2, '0')).join('')
        values.transfer_id = [hex.slice(0, 8), hex.slice(8, 12), hex.slice(12, 16), hex.slice(16, 20), hex.slice(20)].join('-')
    }

    editor.value = { kind: 'bank-transfers', values }
    error.value = ''
    notice.value = ''
    nextTick(() => editorPanel.value?.focus())
}

function openEditor(kind, row, date = today) {
    if (kind === 'transactions' && row?.transfer_id) return openBankTransfer(row.transfer_id)
    const defaults = kind === 'events'
        ? { date, type: 'Event', title: '', description: '', repeat_this: 'Once' }
        : { date, type: 'Debit', bank: 'Wallet', amount: null, perticular: '', perticular_type: 'Other', karaz: false, karaz_user: '' }
    const values = row ? { ...row } : defaults
    if (kind === 'transactions') values.karaz = Boolean(Number(values.karaz))
    const useCalendarForm = ['Dashboard', 'Event list'].includes(tab.value)
        || (kind === 'transactions' && Boolean(values.id) && ['Monthly', 'Annual', 'Account balances', 'Karaz Hishob'].includes(tab.value))
    editor.value = { kind, values, useCalendarForm }
    error.value = ''
    notice.value = ''
    nextTick(() => editorPanel.value?.focus())
}

function createFromDashboard(type, date, useCalendarForm = false) {
    const kind = ['Credit', 'Debit'].includes(type) ? 'transactions' : 'events'
    openEditor(kind, null, date)
    if (useCalendarForm) editor.value.useCalendarForm = true
    editor.value.values.type = type
    if (kind === 'events') editor.value.values.repeat_this = 'Yearly'
}

function saveEditor() {
    const { kind, values } = editor.value
    run(async () => {
        await request(values.id ? kind + '/' + values.id : kind, values.id ? 'PATCH' : 'POST', values)
        editor.value = null
        await load()
    }, 'Saved.')
}

function remove(kind, row) {
    const transfer = kind === 'transactions' ? row.transfer_id : null
    const message = transfer ? 'Delete both entries for this bank transfer?' : 'Delete this ' + (kind === 'events' ? 'event' : 'transaction') + '?'
    if (!window.confirm(message)) return
    run(async () => {
        await request(transfer ? 'bank-transfers/' + transfer : kind + '/' + row.id, 'DELETE')
        if (editor.value?.kind === kind && editor.value.values.id === row.id) editor.value = null
        await load()
    }, 'Deleted.')
}

const ledgerCsvColumns = ['date', 'type', 'bank', 'amount', 'description', 'particular', 'person', 'transfer_id']

function downloadLedgerCsv(filename, records = []) {
    const encode = value => {
        const text = String(value ?? '')
        const safe = /^[\s\uFEFF]*[=+\-@]|^[\t\r\n]/u.test(text) ? "'" + text : text
        return '"' + safe.replaceAll('"', '""') + '"'
    }
    const lines = [ledgerCsvColumns.join(','), ...records.map(row => [
        row.date, row.type, row.bank, row.amount, row.perticular, row.perticular_type, row.karaz_user, row.transfer_id,
    ].map(encode).join(','))]
    const url = URL.createObjectURL(new Blob(['\uFEFF', lines.join('\r\n'), '\r\n'], { type: 'text/csv;charset=utf-8' }))
    const link = Object.assign(document.createElement('a'), { href: url, download: filename })
    document.body.append(link)
    link.click()
    link.remove()
    window.setTimeout(() => URL.revokeObjectURL(url), 1000)
}

function closeLedgerImport() {
    showLedgerImport.value = false
    ledgerImportFile.value = null
    ledgerImportPreview.value = null
}

function pickLedgerFile(event) {
    ledgerImportFile.value = event.target.files[0] ?? null
    ledgerImportPreview.value = null
}

function processLedgerCsv(commit = false) {
    if (!ledgerImportFile.value || (commit && !ledgerImportPreview.value?.ready)) return
    const data = new FormData()
    data.append('file', ledgerImportFile.value)
    if (commit) data.append('commit', '1')
    run(async () => {
        const result = await request('ledger-import', 'POST', data)
        if (!commit) {
            ledgerImportPreview.value = result
            return
        }
        closeLedgerImport()
        await load()
        notice.value = result.imported + ' imported. ' + result.duplicates + ' duplicates and ' + result.linked_transfers + ' linked transfer rows skipped.'
    })
}

function upload(event) {
    const file = event.target.files[0]
    if (!file) return
    const data = new FormData()
    data.append('photo', file)
    run(async () => {
        await request('photo', 'POST', data)
        photoVersion.value++
        await load()
    }, 'Photo updated.')
}

const sum = (entries, type) => entries.reduce((total, row) => total + (row.type === type ? Number(row.amount) : 0), 0)
const balance = entries => sum(entries, 'Credit') - sum(entries, 'Debit')
const isOperatingEntry = row => row.perticular_type?.toLowerCase() !== 'bank'
const financialRows = computed(() => rows.value.filter(isOperatingEntry))
const thisMonth = computed(() => financialRows.value.filter(row => row.date.startsWith(today.slice(0, 7))))
const thisYear = computed(() => financialRows.value.filter(row => row.date.startsWith(today.slice(0, 4))))
const monthlySpend = computed(() => sum(thisMonth.value, 'Debit'))
const ledger = computed(() => {
    if (isLoanReport.value) {
        return rows.value.filter(row => row.karaz_user
            && (!loanPerson.value || row.karaz_user === loanPerson.value)
            && (!loanBank.value || row.bank === loanBank.value))
    }
    return rows.value.filter(row =>
        ((isAccountReport.value && !reportYear.value) || Number(row.date.slice(0, 4)) === reportYear.value) &&
        (tab.value === 'Annual' || !reportMonth.value || Number(row.date.slice(5, 7)) === reportMonth.value) &&
        (!isTransactionReport.value || (
            (!earningsBank.value || row.bank === earningsBank.value) &&
            (!earningsParticular.value || row.perticular_type === earningsParticular.value)
        )))
})
const monthlyReview = computed(() => {
    if (tab.value !== 'Monthly' || !Number.isInteger(year.value) || year.value < 1900 || year.value > 9999 || !month.value) return null
    const period = year.value + '-' + String(month.value).padStart(2, '0')
    const previousMonth = month.value === 1 ? 12 : month.value - 1
    const previousYear = month.value === 1 ? year.value - 1 : year.value
    const previousPeriod = previousYear + '-' + String(previousMonth).padStart(2, '0')
    const previousEntries = financialRows.value.filter(row => row.date.startsWith(previousPeriod)
        && (!earningsBank.value || row.bank === earningsBank.value)
        && (!earningsParticular.value || row.perticular_type === earningsParticular.value))
    const income = sum(summaryRows.value, 'Credit')
    const spending = sum(summaryRows.value, 'Debit')
    const previousSpending = sum(previousEntries, 'Debit')
    const upcomingItems = []
    for (const date of datesOfMonth(period).filter(date => date >= today)) {
        for (const event of events.value) {
            if (occurs(event, date)) upcomingItems.push({ event, date })
            if (upcomingItems.length === 5) break
        }
        if (upcomingItems.length === 5) break
    }

    return { period, previousPeriod, income, spending, previousSpending, upcomingItems }
})
const summaryRows = computed(() => ['Monthly', 'Annual'].includes(tab.value) ? ledger.value.filter(isOperatingEntry) : ledger.value)
function group(entries, key) {
    const groups = new Map()
    for (const row of entries) {
        if (!groups.has(row[key])) groups.set(row[key], [])
        groups.get(row[key]).push(row)
    }
    return [...groups]
}
const accountBalances = computed(() => group(rows.value, 'bank')
    .filter(([bank]) => !earningsBank.value || bank === earningsBank.value)
    .map(([bank, entries]) => ({ bank, amount: balance(entries) }))
    .sort((first, second) => first.bank.localeCompare(second.bank)))

const ledgerGroups = computed(() => {
    if (isTransactionReport.value) {
        const title = tab.value === 'Account balances' ? 'Account transactions' : tab.value === 'Annual' ? 'Annual transaction report' : 'Monthly transaction report'
        return ledger.value.length ? [[title, ledger.value]] : []
    }
    return group(ledger.value, tab.value === 'Karaz Hishob' ? 'karaz_user' : 'bank')
})
const expenses = computed(() => (tab.value === 'Dashboard' ? thisYear.value : ledger.value)
    .filter(row => row.type === 'Debit' && row.perticular_type?.toLowerCase() !== 'bank'))
const breakdown = computed(() => group(expenses.value, 'perticular_type')
    .map(([name, entries]) => ({ name, amount: sum(entries, 'Debit') })).sort((a, b) => b.amount - a.amount))
const particularExpenseRows = computed(() => breakdown.value
    .filter(item => item.amount > 0).map(item => [item.name || 'Other', item.amount]))
const expenseTrendAxis = computed(() => {
    if (isAccountReport.value && !reportYear.value) return 'Year'
    return tab.value === 'Annual' || !reportMonth.value ? 'Month' : 'Day of month'
})
const expenseTrendTitle = computed(() => ({ Year: 'Yearly expenses', Month: 'Monthly expenses', 'Day of month': 'Daily expenses' })[expenseTrendAxis.value])
const expenseTrendRows = computed(() => {
    if (expenseTrendAxis.value === 'Year') {
        const totals = new Map()
        for (const row of expenses.value) {
            const transactionYear = Number(row.date.slice(0, 4))
            totals.set(transactionYear, (totals.get(transactionYear) ?? 0) + Number(row.amount))
        }
        return [...accountYears.value].reverse().map(value => [String(value), totals.get(value) ?? 0])
    }
    if (!Number.isInteger(reportYear.value) || reportYear.value < 1900 || reportYear.value > 9999) return []
    if (expenseTrendAxis.value === 'Month') {
        const totals = new Map()
        for (const row of expenses.value) {
            const monthNumber = Number(row.date.slice(5, 7))
            totals.set(monthNumber, (totals.get(monthNumber) ?? 0) + Number(row.amount))
        }
        return months.map((name, index) => [name.slice(0, 3), totals.get(index + 1) ?? 0])
    }
    const period = reportYear.value + '-' + String(reportMonth.value).padStart(2, '0')
    const totals = new Map(group(expenses.value, 'date').map(([date, entries]) => [date, sum(entries, 'Debit')]))
    return datesOfMonth(period).map(date => [date.slice(8), totals.get(date) ?? 0])
})
const trend = computed(() => Array.from({ length: 6 }, (_, i) => {
    const date = new Date(Number(today.slice(0, 4)), Number(today.slice(5, 7)) - 6 + i, 1)
    const prefix = date.getFullYear() + '-' + String(date.getMonth() + 1).padStart(2, '0')
    return { label: months[date.getMonth()], amount: sum(financialRows.value.filter(row => row.date.startsWith(prefix)), 'Debit') }
}))

function occurs(event, date) {
    if (['Birthday', 'Anniversary'].includes(event.type)) return event.date.slice(5) === date.slice(5)
    if (event.date > date) return false
    switch (event.repeat_this) {
        case 'Daily': return true
        case 'Monthly': return event.date.slice(8) === date.slice(8)
        case 'Yearly': return event.date.slice(5) === date.slice(5)
        default: return event.date === date
    }
}

function datesOfMonth(value) {
    const [y, m] = value.split('-').map(Number)
    const last = new Date(y, m, 0).getDate()
    return Array.from({ length: last }, (_, i) => value + '-' + String(i + 1).padStart(2, '0'))
}

function moveMonth(offset) {
    const [y, m] = calendarMonth.value.split('-').map(Number)
    const date = new Date(y, m - 1 + offset, 1)
    calendarMonth.value = date.getFullYear() + '-' + String(date.getMonth() + 1).padStart(2, '0')
}

const calendarList = computed(() => events.value
    .filter(event => event.editable && (!eventListDate.value || event.date === eventListDate.value))
    .sort((first, second) => first.date.slice(5).localeCompare(second.date.slice(5))))

const calendarDays = computed(() => datesOfMonth(calendarMonth.value).map(date => ({
    date, entries: events.value.filter(event => (tab.value === 'Dashboard' || !eventType.value || event.type === eventType.value) && occurs(event, date)),
})))
const firstWeekday = computed(() => new Date(calendarMonth.value + '-01T00:00:00').getDay())
const dashboardMonthEvents = computed(() => {
    const dates = datesOfMonth(calendarMonth.value)
    return events.value.flatMap(event => {
        const next = dates.find(date => occurs(event, date))
        return next ? [{ ...event, next }] : []
    }).sort((a, b) => a.next.localeCompare(b.next))
})
const dashboardSummaries = computed(() => [
    { title: 'Calendar List', value: events.value.filter(event => event.editable).length, tab: 'Event list', link: 'View List', color: 'dashboard-orange' },
    { title: 'Earnings (Monthly)', value: format(balance(thisMonth.value)), tab: 'Monthly', link: 'View Report', color: 'dashboard-green' },
    { title: 'Earnings (Annual)', value: format(balance(thisYear.value)), tab: 'Annual', link: 'View Report', color: 'bg-gradient-primary-to-secondary' },
    { title: 'Account Balance', value: format(balance(rows.value)), tab: 'Account balances', link: 'View Balance', color: 'dashboard-purple' },
])

function navigateFromDashboard(name, event) {
    if (event && (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey)) return
    year.value = Number(today.slice(0, 4))
    month.value = Number(today.slice(5, 7))
    eventType.value = ''
    navigate(name, event)
}

const upcoming = computed(() => {
    const result = []
    for (const event of events.value) {
        for (let offset = 0; offset <= 366; offset++) {
            const date = new Date(today + 'T00:00:00Z')
            date.setUTCDate(date.getUTCDate() + offset)
            const value = date.toISOString().slice(0, 10)
            if (occurs(event, value)) {
                result.push({ ...event, next: value })
                break
            }
        }
    }
    return result.sort((a, b) => a.next.localeCompare(b.next)).slice(0, 7)
})
</script>

<template>
    <div v-if="!ready || !user" id="layoutAuthentication" class="bg-purple">
        <div id="layoutAuthentication_content">
            <main class="container-xl px-4">
                <div class="row justify-content-center">
                    <div class="col-12 col-sm-10 col-md-8 pt-3 pt-sm-5" :class="registering ? 'col-lg-7' : 'col-lg-5'">
                        <section class="card shadow-lg border-0 rounded-lg mt-2 mt-sm-5 mb-4">
                            <div class="card-header justify-content-center">
                                <img :src="logo" class="asg-logo" alt="ASG">
                            </div>
                            <div v-if="!ready" class="card-body text-center" role="status">Loading ASG…</div>
                            <template v-else>
                                <div class="card-body">
                                    <h1 class="h3 fw-bold text-center">{{ registering ? 'Create Account' : 'Login' }}</h1>
                                    <p class="text-center text-muted">Make life simpler and easier with <strong>ASG</strong> and stay connected with family.</p>
                                    <p v-if="error" class="alert alert-danger" role="alert">{{ error }}</p>
                                    <form class="workspace-form" @submit.prevent="authenticate">
                                        <label v-if="registering">Full name<input class="form-control form-control-sm" v-model="credentials.name" required autocomplete="name" placeholder="Enter full name"></label>
                                        <label>Email<input class="form-control form-control-sm" v-model="credentials.email" type="email" required autocomplete="email" placeholder="Enter email address"></label>
                                        <label>Password<input class="form-control form-control-sm" v-model="credentials.password" :type="showPassword && !registering ? 'text' : 'password'" required :autocomplete="registering ? 'new-password' : 'current-password'" placeholder="Enter password"></label>
                                        <label v-if="registering">Confirm password<input class="form-control form-control-sm" v-model="credentials.password_confirmation" type="password" required autocomplete="new-password" placeholder="Confirm password"></label>
                                        <label v-else class="checkbox justify-content-end"><input class="form-check-input" v-model="showPassword" type="checkbox">Show password</label>
                                        <div class="d-flex justify-content-end mt-2">
                                            <button type="submit" class="btn btn-sm btn-purple" :disabled="busy">{{ registering ? 'Create Account' : 'Login' }}</button>
                                        </div>
                                    </form>
                                </div>
                                <div class="card-footer text-center">
                                    <button type="button" class="btn btn-link btn-sm" @click="registering = !registering; credentials = {}; showPassword = false; error = ''">{{ registering ? 'Have an account? Go to login' : 'Need an account? Sign up' }}</button>
                                </div>
                            </template>
                        </section>
                    </div>
                </div>
            </main>
        </div>
        <footer class="footer-admin footer-dark mt-auto">
            <div class="container-xl px-4 small">Copyright © ASG 2024</div>
        </footer>
    </div>
    <div v-else class="nav-fixed" :class="{ 'sidenav-toggled': sidebarToggled }">
        <nav class="topnav navbar navbar-expand shadow justify-content-between justify-content-sm-start navbar-light bg-white" aria-label="Top navigation">
            <button type="button" class="btn btn-icon btn-transparent-dark me-2 ms-lg-2" aria-label="Toggle navigation" aria-controls="layoutSidenav_nav" :aria-expanded="sidebarToggled" @click="sidebarToggled = !sidebarToggled">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M3 6h18M3 12h18M3 18h18"/></svg>
            </button>
            <a class="navbar-brand workspace-brand pe-0 pe-sm-3 ps-2" :href="pageUrls.Dashboard" @click="navigate('Dashboard', $event)"><img :src="logo" class="asg-logo" alt="ASG"></a>
            <div class="navbar-nav flex-row align-items-center ms-auto">
                <details name="workspace-navbar" class="dropdown dropdown-notifications navbar-alerts d-none d-sm-block me-3">
                    <summary class="btn btn-icon btn-transparent-dark" aria-label="Alerts Center">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9M10.3 21a2 2 0 0 0 3.4 0"/></svg>
                    </summary>
                    <div class="dropdown-menu dropdown-menu-end border-0 shadow show">
                        <h2 class="dropdown-header dropdown-notifications-header">Alerts Center</h2>
                        <p v-if="!upcoming.length" class="mb-0 p-3 text-muted">No upcoming events.</p>
                        <button v-for="event in upcoming.slice(0, 4)" :key="event.id" type="button" class="dropdown-item text-wrap"
                            @click="$event.currentTarget.closest('details').open = false; openEditor('events', event)">
                            <small class="d-block text-muted">{{ dateName(event.next, { day: 'numeric', month: 'short', year: 'numeric' }) }}</small>
                            {{ event.title || event.type }}
                        </button>
                    </div>
                </details>
                <details name="workspace-navbar" class="dropdown dropdown-user me-2 me-lg-4">
                <summary class="btn btn-icon btn-transparent-dark" aria-label="Account menu"><img :src="avatar" class="account-avatar img-fluid" alt=""></summary>
                <div class="dropdown-menu dropdown-menu-end border-0 shadow show">
                    <div class="dropdown-header d-flex align-items-center">
                        <img :src="avatar" class="account-avatar dropdown-user-img" alt="">
                        <div class="dropdown-user-details">
                            <div class="dropdown-user-details-name">{{ user.name }}</div>
                            <div class="dropdown-user-details-email">{{ user.email }}</div>
                        </div>
                    </div>
                    <div class="dropdown-divider"></div>
                    <button type="button" class="dropdown-item" @click="$event.currentTarget.closest('details').open = false; navigate('Profile')">Account</button>
                    <button type="button" class="dropdown-item" :disabled="busy" @click="signOut">Logout</button>
                </div>
                </details>
            </div>
        </nav>
        <div id="layoutSidenav">
            <div id="layoutSidenav_nav">
                <nav class="sidenav shadow-right sidenav-light" aria-label="Workspace">
                    <div class="sidenav-menu">
                        <div class="nav">
                            <a :href="pageUrls.Dashboard" class="nav-link" :class="{ active: tab === 'Dashboard' }" :aria-current="tab === 'Dashboard' ? 'page' : undefined" @click="navigate('Dashboard', $event)">
                                <span class="nav-link-icon"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="m2 12 4 0 3-8 6 16 3-8h4"/></svg></span>Dashboard
                            </a>
                            <div class="sidenav-menu-heading">Plugins</div>
                            <a v-for="[name, label] in [['Calendar', 'Calendar'], ['Event list', 'Calendar Events']]" :key="name" :href="pageUrls[name]" class="nav-link" :class="{ active: name === tab }" :aria-current="name === tab ? 'page' : undefined" @click="navigate(name, $event)">
                                <span class="nav-link-icon"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4m8-4v4"/></svg></span>{{ label }}
                            </a>
                            <div class="sidenav-menu-heading">Core</div>
                            <button type="button" class="nav-link sidenav-trigger" :aria-expanded="transactionsExpanded" aria-controls="transaction-links" @click="transactionsExpanded = !transactionsExpanded">
                                <span class="nav-link-icon"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M6 20v-6m6 6V10m6 10V4"/></svg></span>Transaction
                                <span class="sidenav-collapse-arrow" aria-hidden="true">⌄</span>
                            </button>
                            <div v-show="transactionsExpanded" id="transaction-links">
                                <div class="sidenav-menu-nested nav">
                                    <a v-for="(label, name) in ledgerTabs" :key="name" :href="pageUrls[name]" class="nav-link" :class="{ active: name === tab }" :aria-current="name === tab ? 'page' : undefined" @click="navigate(name, $event)">{{ label }}</a>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="sidenav-footer">
                        <div class="sidenav-footer-content">
                            <div class="sidenav-footer-subtitle">Logged in as</div>
                            <div class="sidenav-footer-title">{{ user.name }}</div>
                        </div>
                    </div>
                </nav>
            </div>
            <div id="layoutSidenav_content">
                <button v-if="sidebarToggled" type="button" class="sidenav-dismiss d-lg-none" aria-label="Close navigation" @click="sidebarToggled = false"></button>
                <main>
                    <header class="page-header page-header-dark bg-gradient-primary-to-secondary pb-10">
                        <div class="container-xl px-4">
                            <div class="page-header-content pt-4">
                                <div class="row align-items-center justify-content-between">
                                    <div class="col-auto mt-4">
                                        <h1 class="page-header-title">{{ ledgerTabs[tab] || (tab === 'Event list' ? 'Calendar List' : tab) }}</h1>
                                        <div class="page-header-subtitle">Make life simpler and easier with <strong>ASG</strong> and stay connected with family.</div>
                                    </div>
                                    <div v-if="tab === 'Event list'" class="col-auto mt-4 actions">
                                        <input type="date" class="form-control" v-model="eventListDate" aria-label="Filter calendar events by date">
                                        <button v-if="eventListDate" type="button" class="btn btn-sm btn-light" @click="eventListDate = ''">Clear</button>
                                    </div>
                                    <div v-else class="col-auto mt-4 actions">
                                        <button v-if="['Dashboard', 'Calendar'].includes(tab)" type="button" class="btn btn-sm btn-light" @click="openEditor('events')">Add event</button>
                                        <button v-if="tab === 'Dashboard' || isTransactionReport" type="button" class="btn btn-sm btn-light" @click="openBankTransfer()">Bank transfer</button>
                                        <button v-if="!['Calendar', 'Event list', 'Profile'].includes(tab)" type="button" class="btn btn-sm btn-purple" @click="openEditor('transactions')">Add transaction</button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </header>
                    <div class="container-xl px-4 mt-n10">
                    <p v-if="error && !editor" class="alert alert-danger" role="alert">{{ error }}</p>
                    <p v-if="notice" class="alert alert-success" role="status">{{ notice }}</p>

                    <Dashboard
                        v-if="tab === 'Dashboard'"
                        :calendar-month="calendarMonth"
                        :days="calendarDays"
                        :first-weekday="firstWeekday"
                        :today="today"
                        :upcoming="upcoming"
                        :month-events="dashboardMonthEvents"
                        :spending="monthlySpend"
                        :limit="Number(user.month_limit)"
                        :trend="trend"
                        :breakdown="breakdown"
                        :summaries="dashboardSummaries"
                        :page-urls="pageUrls"
                        :format="format"
                        :date-name="dateName"
                        @change-month="moveMonth"
                        @create="createFromDashboard"
                        @view-event="openEditor('events', $event)"
                        @navigate="navigateFromDashboard"
                    />

                    <template v-else-if="tab === 'Calendar' || tab === 'Event list'">
                        <div v-if="tab === 'Calendar'" class="card toolbar flex-row">
                            <div class="actions">
                                <button type="button" class="btn btn-sm btn-outline-purple" aria-label="Previous month" @click="moveMonth(-1)">‹</button>
                                <strong>{{ dateName(calendarMonth + '-01', { month: 'long', year: 'numeric' }) }}</strong>
                                <button type="button" class="btn btn-sm btn-outline-purple" aria-label="Next month" @click="moveMonth(1)">›</button>
                                <button type="button" class="btn btn-sm btn-outline-purple" @click="calendarMonth = today.slice(0, 7)">Today</button>
                            </div>
                            <label>Type<select class="form-select form-select-sm" v-model="eventType"><option value="">All types</option><option v-for="type in eventTypes" :key="type">{{ type }}</option></select></label>
                        </div>
                        <section v-if="tab === 'Calendar'" class="card panel calendar">
                            <span v-for="day in ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']" :key="day" class="weekday">{{ day }}</span>
                            <div v-for="blank in firstWeekday" :key="'blank-' + blank" class="day"></div>
                            <div v-for="day in calendarDays" :key="day.date" class="day" :class="{ today: day.date === today }">
                                <button class="day-number" :aria-label="'Add event on ' + day.date" @click="openEditor('events', null, day.date)">{{ Number(day.date.slice(8)) }}</button>
                                <button v-for="event in day.entries" :key="event.id" class="event-chip btn btn-xs btn-purple-soft text-purple" :title="event.title" @click="openEditor('events', event)">{{ event.title || event.type }}</button>
                            </div>
                        </section>
                        <section v-else class="card" aria-label="Calendar events">
                            <div class="card-body p-3">
                                <div v-if="calendarList.length" class="row g-2">
                                    <div v-for="event in calendarList" :key="event.id" class="col-6 col-md-4 col-xl-3">
                                        <button type="button" class="card h-100 w-100 text-start text-white border-0"
                                            :style="{ backgroundImage: eventCardBackgrounds[event.type] || eventCardBackgrounds.Birthday, backgroundColor: event.type === 'Birthday' ? '#0061f2' : undefined }"
                                            @click="openEditor('events', event)">
                                            <span class="card-body w-100">
                                                <span class="d-block small">{{ dateName(event.date, { month: 'long' }) }} - {{ event.type }}</span>
                                                <span class="d-block fs-4 fw-bold">{{ event.date.slice(8) }}</span>
                                                <span class="d-block fw-semibold text-break">{{ event.title }}</span>
                                            </span>
                                        </button>
                                    </div>
                                </div>
                                <p v-else class="mb-0 text-muted">{{ eventListDate ? 'No events on this date.' : 'No calendar events yet.' }}</p>
                            </div>
                        </section>
                    </template>

                    <template v-else-if="tab === 'Profile'">
                        <div class="card mb-4">
                            <div class="card-body p-3">
                                <div class="row g-3">
                                    <div class="col-12 col-xl-4">
                                        <section class="card">
                                            <h2 class="card-header h6 mb-0">Profile Picture</h2>
                                            <div class="card-body text-center">
                                                <img :src="avatar" class="img-account-profile profile-avatar rounded-circle mb-2" alt="Profile photo">
                                                <p id="profile-photo-help" class="small text-muted mb-3">JPG, PNG, or WebP up to 2 MB.</p>
                                                <label class="btn btn-sm btn-primary mb-0">
                                                    Upload new image
                                                    <input class="visually-hidden" type="file" accept="image/jpeg,image/png,image/webp" aria-describedby="profile-photo-help" :disabled="busy" @change="upload">
                                                </label>
                                            </div>
                                        </section>
                                    </div>
                                    <div class="col-12 col-xl-8">
                                        <section class="card mb-3">
                                            <h2 class="card-header h6 mb-0">Calendar reminders</h2>
                                            <div class="card-body">
                                                <p class="small text-muted">Receive a push reminder at 8:00 AM IST when you have calendar items that day.</p>
                                                <div v-if="canSubscribeToPush" class="d-flex flex-wrap gap-2">
                                                    <button type="button" class="btn btn-sm btn-primary" :disabled="busy" @click="enableCalendarPush">Enable on this device</button>
                                                    <button type="button" class="btn btn-sm btn-outline-secondary" :disabled="busy" @click="disableCalendarPush">Disable on this device</button>
                                                </div>
                                                <p v-else class="small text-muted mb-0">Push reminders are unavailable on this device or server.</p>
                                            </div>
                                        </section>
                                        <section class="card mb-3">
                                            <h2 class="card-header h6 mb-0">Account Details</h2>
                                            <div class="card-body">
                                                <form @submit.prevent="run(async () => { await request('profile', 'PATCH', profile); await load() }, 'Profile updated.')">
                                                    <div class="row g-3 mb-3">
                                                        <label class="col-12 col-md-6 small">Name<input class="form-control form-control-sm mt-1" v-model="profile.name" autocomplete="name" required></label>
                                                        <label class="col-12 col-md-6 small">Email<input class="form-control form-control-sm mt-1" type="email" :value="user.email" readonly></label>
                                                        <label v-for="[key, label, type] in [['mobile','Phone number','tel'],['dob','Birthday','date'],['address','Address','text'],['state','State','text'],['city','City','text'],['pincode','PIN code','text'],['month_limit','Monthly expense limit','number']]" :key="key" class="col-12 col-md-6 small">
                                                            {{ label }}
                                                            <input class="form-control form-control-sm mt-1" v-model="profile[key]" :type="type" :min="type === 'number' ? 0 : undefined" :required="key === 'month_limit'">
                                                        </label>
                                                    </div>
                                                    <button type="submit" class="btn btn-sm btn-primary" :disabled="busy">Save changes</button>
                                                </form>
                                            </div>
                                        </section>
                                        <section class="card">
                                            <h2 class="card-header h6 mb-0">Password Change</h2>
                                            <div class="card-body">
                                                <form @submit.prevent="run(async () => { await request('password', 'PUT', passwords); passwords = {} }, 'Password updated.')">
                                                    <div class="row g-3 mb-3">
                                                        <label class="col-12 col-md-6 small">Current password<input class="form-control form-control-sm mt-1" v-model="passwords.current_password" type="password" autocomplete="current-password" required></label>
                                                        <label class="col-12 col-md-6 small">New password<input class="form-control form-control-sm mt-1" v-model="passwords.password" type="password" autocomplete="new-password" required></label>
                                                        <label class="col-12 col-md-6 small">Confirm password<input class="form-control form-control-sm mt-1" v-model="passwords.password_confirmation" type="password" autocomplete="new-password" required></label>
                                                    </div>
                                                    <button type="submit" class="btn btn-sm btn-primary" :disabled="busy">Save changes</button>
                                                </form>
                                            </div>
                                        </section>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </template>

                    <template v-else>
                        <section v-if="tab === 'Account balances' && accountBalances.length" class="card panel">
                            <h2>All-time account balances</h2>
                            <div class="row g-3 mt-1">
                                <div v-for="account in accountBalances" :key="account.bank" class="col-6 col-md-4 col-xl-3">
                                    <span class="d-block text-muted">{{ account.bank }}</span>
                                    <strong>{{ format(account.amount) }}</strong>
                                </div>
                            </div>
                        </section>
                        <div v-if="isLoanReport" class="card toolbar flex-row">
                            <label>Person<select class="form-select form-select-sm" v-model="loanPerson"><option value="">All people</option><option v-for="person in people" :key="person">{{ person }}</option></select></label>
                            <label>Bank<select class="form-select form-select-sm" v-model="loanBank"><option value="">All banks</option><option v-for="bank in accounts" :key="bank">{{ bank }}</option></select></label>
                        </div>
                        <div v-if="isTransactionReport" class="card toolbar flex-row">
                            <template v-if="isAccountReport">
                                <label>Year<select class="form-select form-select-sm" v-model="accountYear"><option :value="0">All years</option><option v-for="value in accountYears" :key="value" :value="value">{{ value }}</option></select></label>
                                <label>Month<select class="form-select form-select-sm" v-model="accountMonth"><option :value="0">All months</option><option v-for="(name, i) in months" :key="name" :value="i + 1">{{ name }}</option></select></label>
                            </template>
                            <label v-else>Year<input class="form-control form-control-sm" v-model.number="year" type="number" min="1900" max="9999"></label>
                            <label v-if="!isAccountReport && tab !== 'Annual'">Month<select class="form-select form-select-sm" v-model="month"><option v-for="(name, i) in months" :key="name" :value="i + 1">{{ name }}</option></select></label>
                            <template v-if="isTransactionReport">
                                <label>Bank<select class="form-select form-select-sm" v-model="earningsBank"><option value="">All banks</option><option v-for="bank in accounts" :key="bank">{{ bank }}</option></select></label>
                                <label>Particular<select class="form-select form-select-sm" v-model="earningsParticular"><option value="">All particulars</option><option v-for="name in categories" :key="name">{{ name }}</option></select></label>
                            </template>
                        </div>
                        <div v-if="isTransactionReport || isLoanReport" class="d-flex flex-wrap justify-content-end gap-2 mb-3">
                            <button type="button" class="btn btn-sm btn-outline-purple" :disabled="!ledger.length" @click="downloadLedgerCsv('asg-ledger-' + today + '.csv', ledger)">Export filtered CSV</button>
                            <button type="button" class="btn btn-sm btn-outline-purple" :aria-expanded="showLedgerImport" aria-controls="ledger-csv-import" @click="showLedgerImport ? closeLedgerImport() : showLedgerImport = true">Import CSV</button>
                        </div>
                        <section v-if="showLedgerImport && (isTransactionReport || isLoanReport)" id="ledger-csv-import" class="card panel">
                            <div class="section-header">
                                <h2>Import transactions</h2>
                                <button type="button" class="btn btn-sm btn-outline-purple" @click="downloadLedgerCsv('asg-ledger-template.csv')">Download CSV template</button>
                            </div>
                            <p class="small text-muted">Use up to 2,000 rows with dates in YYYY-MM-DD format. Linked bank transfer rows are skipped to keep each pair intact.</p>
                            <form class="workspace-form" @submit.prevent="processLedgerCsv()">
                                <label>CSV file<input class="form-control form-control-sm" type="file" accept=".csv,text/csv" :disabled="busy" required @change="pickLedgerFile"></label>
                                <div><button type="submit" class="btn btn-sm btn-outline-purple" :disabled="!ledgerImportFile || busy">Preview import</button></div>
                            </form>
                            <template v-if="ledgerImportPreview">
                                <p class="mt-3 mb-2" role="status">{{ ledgerImportPreview.ready }} ready · {{ ledgerImportPreview.duplicates }} duplicates · {{ ledgerImportPreview.linked_transfers }} linked transfer rows skipped</p>
                                <div v-if="ledgerImportPreview.errors.length" class="alert alert-warning">
                                    <p class="mb-1">Fix {{ ledgerImportPreview.errors.length }} invalid rows before importing.</p>
                                    <ul class="mb-0">
                                        <li v-for="issue in ledgerImportPreview.errors.slice(0, 10)" :key="issue.row">Row {{ issue.row }} — {{ issue.message }}</li>
                                    </ul>
                                </div>
                                <div v-if="ledgerImportPreview.sample.length" class="table-responsive mb-3">
                                    <table class="table table-sm mb-0">
                                        <caption>First {{ ledgerImportPreview.sample.length }} ready rows</caption>
                                        <thead><tr><th>Date</th><th>Bank</th><th>Type</th><th>Description</th><th>Amount</th></tr></thead>
                                        <tbody><tr v-for="(row, index) in ledgerImportPreview.sample" :key="index"><td>{{ row.date }}</td><td>{{ row.bank }}</td><td>{{ row.type }}</td><td>{{ row.perticular }}</td><td>{{ format(Number(row.amount)) }}</td></tr></tbody>
                                    </table>
                                </div>
                                <button type="button" class="btn btn-sm btn-purple" :disabled="!ledgerImportPreview.ready || ledgerImportPreview.errors.length > 0 || busy" @click="processLedgerCsv(true)">Import transactions</button>
                            </template>
                        </section>
                        <div class="cards">
                            <article class="card"><span>{{ isLoanReport ? 'Loan credits' : 'Credit' }}</span><strong>{{ format(sum(summaryRows, 'Credit')) }}</strong></article>
                            <article class="card"><span>{{ isLoanReport ? 'Loan debits' : 'Debit' }}</span><strong>{{ format(sum(summaryRows, 'Debit')) }}</strong></article>
                            <article class="card"><span>{{ tab === 'Karaz Hishob' ? 'Remaining balance' : tab === 'Account balances' ? 'Period net movement' : 'Net balance' }}</span><strong>{{ format(balance(summaryRows) * (tab === 'Karaz Hishob' ? -1 : 1)) }}</strong></article>
                        </div>
                        <section v-if="monthlyReview" class="card panel">
                            <div class="section-header">
                                <h2>Monthly Review</h2>
                                <span class="text-muted">{{ dateName(monthlyReview.period + '-01', { month: 'long', year: 'numeric' }) }}</span>
                            </div>
                            <div class="row g-3">
                                <div class="col-12 col-lg-6">
                                    <dl class="mb-0">
                                        <dt>Spending compared with {{ dateName(monthlyReview.previousPeriod + '-01', { month: 'long', year: 'numeric' }) }}</dt>
                                        <dd>{{ format(monthlyReview.spending) }} vs {{ format(monthlyReview.previousSpending) }}
                                            <span v-if="monthlyReview.spending !== monthlyReview.previousSpending">
                                                ({{ format(Math.abs(monthlyReview.spending - monthlyReview.previousSpending)) }} {{ monthlyReview.spending > monthlyReview.previousSpending ? 'higher' : 'lower' }})
                                            </span>
                                        </dd>
                                        <dt>Largest expense category</dt>
                                        <dd>{{ breakdown.length ? (breakdown[0].name || 'Other') + ' · ' + format(breakdown[0].amount) : 'No recorded expenses' }}</dd>
                                        <dt>Income less spending</dt>
                                        <dd class="mb-0">{{ format(monthlyReview.income - monthlyReview.spending) }}</dd>
                                    </dl>
                                </div>
                                <div class="col-12 col-lg-6">
                                    <h3 class="h6">Upcoming calendar items this month</h3>
                                    <ul v-if="monthlyReview.upcomingItems.length" class="list-unstyled mb-0">
                                        <li v-for="{ event, date } in monthlyReview.upcomingItems" :key="event.id + ':' + date" class="d-flex justify-content-between gap-2 py-1">
                                            <button type="button" class="btn btn-link btn-sm text-start p-0" @click="openEditor('events', event)">{{ event.title || event.type }}</button>
                                            <small class="text-nowrap text-muted">{{ dateName(date, { day: 'numeric', month: 'short' }) }}</small>
                                        </li>
                                    </ul>
                                    <p v-else class="text-muted mb-0">No upcoming items for this month.</p>
                                </div>
                            </div>
                        </section>
                        <div v-if="isTransactionReport" class="row g-3 mb-3">
                            <div class="col-12 col-lg-5">
                                <section class="card panel h-100">
                                    <h2>Expenses by particular</h2>
                                    <GoogleExpenseChart v-if="particularExpenseRows.length" :rows="particularExpenseRows" label="Expenses by particular" :format="format" donut />
                                    <p v-else class="text-muted mb-0">No expenses match these filters.</p>
                                </section>
                            </div>
                            <div class="col-12 col-lg-7">
                                <section class="card panel h-100">
                                    <h2>{{ expenseTrendTitle }}</h2>
                                    <GoogleExpenseChart v-if="expenseTrendRows.length" :rows="expenseTrendRows"
                                        :label="expenseTrendTitle"
                                        :line-axis="expenseTrendAxis"
                                        :format="format" line />
                                    <p v-else class="text-muted mb-0">Choose a valid reporting period.</p>
                                </section>
                            </div>
                        </div>
                        <p v-if="!ledgerGroups.length" class="card panel muted">No transactions match this view.</p>
                        <section v-for="[name, entries] in ledgerGroups" :key="name" class="card panel">
                            <div class="section-header"><h2>{{ name }}</h2><strong>{{ format(balance(entries) * (tab === 'Karaz Hishob' ? -1 : 1)) }}</strong></div>
                            <div class="table-responsive mt-3">
                                <table class="table table-bordered table-striped table-hover mb-0">
                                    <thead>
                                        <tr>
                                            <th scope="col" class="text-nowrap">Date</th>
                                            <th v-if="isTransactionReport || isLoanReport" scope="col" class="text-nowrap">Bank</th>
                                            <th scope="col">Description</th>
                                            <th scope="col">Particular</th>
                                            <th v-if="isTransactionReport || isLoanReport" scope="col">Type</th>
                                            <th scope="col" class="text-nowrap">Amount</th>
                                            <th scope="col" class="text-nowrap">Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr v-for="row in entries" :key="row.id">
                                            <td class="text-nowrap">{{ row.date }}</td>
                                            <td v-if="isTransactionReport || isLoanReport" class="text-nowrap">{{ row.bank }}</td>
                                            <td>{{ row.perticular }}</td>
                                            <td>{{ row.perticular_type }}</td>
                                            <td v-if="isTransactionReport || isLoanReport">{{ row.type }}</td>
                                            <td class="text-nowrap" :class="row.type === 'Credit' ? 'text-success' : 'text-danger'">{{ row.type === 'Credit' ? '+' : '−' }}{{ format(row.amount) }}</td>
                                            <td class="text-nowrap">
                                                <div class="d-inline-flex gap-2">
                                                    <button type="button" class="btn btn-sm btn-outline-purple" aria-label="Edit transaction" title="Edit transaction" @click="openEditor('transactions', row)">
                                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m16 3 5 5M3 21l5-1L21 7a2.1 2.1 0 0 0-4-4L4 16l-1 5Z"/></svg>
                                                    </button>
                                                    <button type="button" class="btn btn-sm btn-outline-purple" aria-label="Delete transaction" title="Delete transaction" @click="remove('transactions', row)">
                                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 6h18M8 6V4h8v2m3 0-1 14H6L5 6m5 4v6m4-6v6"/></svg>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                        </section>
                    </template>
                    </div>
                </main>
                <footer class="footer-admin footer-light mt-auto">
                    <div class="container-xl px-4 small">Copyright © ASG 2024</div>
                </footer>
            </div>
        </div>


        <nav v-show="!sidebarToggled && !editor" class="mobile-bottom-nav" aria-label="Mobile navigation">
            <a :href="pageUrls.Dashboard" aria-label="Home" :aria-current="tab === 'Dashboard' ? 'page' : undefined" @click="navigate('Dashboard', $event)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z"/></svg>
            </a>
            <a :href="pageUrls.Calendar" aria-label="Calendar" :aria-current="tab === 'Calendar' ? 'page' : undefined" @click="navigate('Calendar', $event)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 10h18"/></svg>
            </a>
            <details ref="mobileQuickAdd" class="mobile-quick-add" @keydown.esc="closeMobileQuickAdd(true)">
                <summary class="btn btn-icon btn-purple" aria-label="Quick add">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
                </summary>
                <div class="card shadow mobile-quick-actions">
                    <button v-for="type in ['Event', 'ToDo', 'Birthday', 'Anniversary', 'Credit', 'Debit']" :key="type" type="button"
                        class="btn btn-sm btn-outline-purple text-start" @click="createFromDashboard(type, today, true); closeMobileQuickAdd()">
                        Add {{ type === 'ToDo' ? 'to-do' : type.toLowerCase() }}
                    </button>
                    <button type="button" class="btn btn-sm btn-outline-purple text-start" @click="openBankTransfer(); closeMobileQuickAdd()">Bank transfer</button>
                </div>
            </details>
            <a :href="pageUrls.Monthly" aria-label="Monthly expenses" :aria-current="tab === 'Monthly' ? 'page' : undefined" @click="navigate('Monthly', $event)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 3v18h18M8 16v-4m5 4V8m5 8V5"/></svg>
            </a>
            <a :href="pageUrls.Profile" aria-label="Profile" :aria-current="tab === 'Profile' ? 'page' : undefined" @click="navigate('Profile', $event)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21v-2a4 4 0 0 1 4-4h8a4 4 0 0 1 4 4v2"/></svg>
            </a>
        </nav>

        <div v-if="editor" class="overlay" @keydown.esc="editor = null">
            <section ref="editorPanel" tabindex="-1" class="card editor-panel panel" role="dialog" aria-modal="true" aria-labelledby="editor-title">
                <div class="section-header"><h2 id="editor-title">{{ editor.kind === 'bank-transfers' ? (editor.values.id ? 'Edit bank transfer' : 'Bank transfer') : editor.values.editable === false ? 'Event details' : editor.useCalendarForm ? (editor.values.id ? 'Update ' : 'Add ') + editor.values.type : (editor.values.id ? 'Edit ' : 'Add ') + (editor.kind === 'events' ? 'event' : 'transaction') }}</h2><button type="button" class="btn btn-sm btn-outline-purple" aria-label="Close editor" @click="editor = null">×</button></div>
                <p v-if="error" class="alert alert-danger" role="alert">{{ error }}</p>
                <form v-if="editor.kind === 'bank-transfers'" class="workspace-form" @submit.prevent="saveEditor">
                    <fieldset :disabled="busy">
                        <div class="row g-2">
                            <label class="col-12 col-sm-6">From account
                                <select class="form-select form-select-sm" v-model="editor.values.from_bank" required>
                                    <option value="" disabled>Select account</option>
                                    <option v-for="bank in accounts" :key="bank" :disabled="bank === editor.values.to_bank">{{ bank }}</option>
                                </select>
                            </label>
                            <label class="col-12 col-sm-6">To account
                                <select class="form-select form-select-sm" v-model="editor.values.to_bank" required>
                                    <option value="" disabled>Select account</option>
                                    <option v-for="bank in accounts" :key="bank" :disabled="bank === editor.values.from_bank">{{ bank }}</option>
                                </select>
                            </label>
                            <label class="col-6">Amount (INR)<input class="form-control form-control-sm" v-model="editor.values.amount" type="number" min="0.01" max="2147483647.99" step="0.01" required></label>
                            <label class="col-6">Date<input class="form-control form-control-sm" v-model="editor.values.date" type="date" required></label>
                        </div>
                    </fieldset>
                    <p class="small text-muted mb-0">Records a debit from the source and a credit to the destination under Bank.</p>
                    <div class="d-flex justify-content-end"><button type="submit" class="btn btn-sm btn-purple" :disabled="busy">{{ editor.values.id ? 'Update transfer' : 'Save transfer' }}</button></div>
                </form>
                <form v-else-if="editor.useCalendarForm" autocomplete="off" @submit.prevent="saveEditor">
                    <fieldset class="row g-2" :disabled="editor.values.editable === false || busy">
                        <template v-if="editor.kind === 'events'">
                            <div class="col-6">
                                <label class="form-label" for="dashboard-title">Title</label>
                                <input id="dashboard-title" class="form-control form-control-sm" v-model="editor.values.title" placeholder="Title..." required>
                            </div>
                            <div class="col-6">
                                <label class="form-label" for="dashboard-date">Date</label>
                                <input id="dashboard-date" class="form-control form-control-sm" v-model="editor.values.date" type="date" required>
                            </div>
                            <div class="col-12">
                                <label class="form-label" for="dashboard-description">Description</label>
                                <input id="dashboard-description" class="form-control form-control-sm" v-model="editor.values.description" placeholder="Description...">
                            </div>
                            <fieldset v-if="!['Birthday', 'Anniversary'].includes(editor.values.type)" class="col-12">
                                <legend class="form-label fs-6 mb-1">Repeat</legend>
                                <div class="d-flex flex-wrap justify-content-between gap-2">
                                    <label v-for="repeat in ['Once', 'Daily', 'Monthly', 'Yearly']" :key="repeat">
                                        <input v-model="editor.values.repeat_this" type="radio" name="dashboard-repeat" :value="repeat"> {{ repeat }}
                                    </label>
                                </div>
                            </fieldset>
                        </template>
                        <template v-else>
                            <fieldset class="col-6">
                                <legend class="form-label fs-6 mb-1">Transaction</legend>
                                <div class="d-flex flex-wrap gap-2">
                                    <label v-for="type in ['Credit', 'Debit']" :key="type">
                                        <input v-model="editor.values.type" type="radio" name="dashboard-transaction-type" :value="type"> {{ type }}
                                    </label>
                                </div>
                            </fieldset>
                            <div class="col-6">
                                <label class="form-label" for="dashboard-transaction-date">Date</label>
                                <input id="dashboard-transaction-date" class="form-control form-control-sm" v-model="editor.values.date" type="date" required>
                            </div>
                            <div class="col-6">
                                <label class="form-label" for="dashboard-bank">Bank</label>
                                <select id="dashboard-bank" class="form-select form-select-sm" v-model="editor.values.bank" required>
                                    <option v-for="name in accounts" :key="name" :value="name">{{ name }}</option>
                                </select>
                            </div>
                            <div class="col-6">
                                <label class="form-label" for="dashboard-amount">Amount</label>
                                <input id="dashboard-amount" class="form-control form-control-sm" v-model.number="editor.values.amount" type="number" min="0.01" step="0.01" placeholder="Amount..." required>
                            </div>
                            <div class="col-6">
                                <label class="form-label" for="dashboard-particular">Particular</label>
                            </div>
                            <div class="col-6">
                                <input class="form-control form-control-sm text-end" v-model="editor.values.perticular_type" @input="editor.values.perticular_type = $event.target.value.replace(/\s/g, '')" type="search" list="dashboard-categories" aria-label="Particular type" required>
                                <datalist id="dashboard-categories"><option v-for="name in categories" :key="name" :value="name"></option></datalist>
                            </div>
                            <div class="col-12">
                                <input id="dashboard-particular" class="form-control form-control-sm" v-model="editor.values.perticular" placeholder="Particular..." required>
                            </div>
                            <div class="col-6">
                                <label class="form-check-label">
                                    <input class="form-check-input" v-model="editor.values.karaz" @change="editor.values.karaz_user = ''" type="checkbox"> Karaz Transaction
                                </label>
                            </div>
                            <div v-if="editor.values.karaz" class="col-6">
                                <input class="form-control form-control-sm" v-model="editor.values.karaz_user" type="search" list="dashboard-people" placeholder="Name of Person" aria-label="Name of Person" required>
                                <datalist id="dashboard-people"><option v-for="name in people" :key="name" :value="name"></option></datalist>
                            </div>
                        </template>
                    </fieldset>
                    <div class="d-flex justify-content-between mt-3">
                        <button v-if="editor.kind === 'events' && editor.values.id && editor.values.editable !== false" type="button" class="btn btn-sm btn-outline-danger" :disabled="busy" @click="remove('events', editor.values)">Delete</button>
                        <button v-if="editor.values.editable !== false" type="submit" class="btn btn-sm ms-auto" :class="editor.values.id ? 'btn-purple' : 'btn-outline-purple'" :disabled="busy">{{ editor.values.id ? 'Update' : 'Save' }}</button>
                    </div>
                </form>
                <form v-else class="workspace-form" @submit.prevent="saveEditor">
                    <fieldset :disabled="editor.values.editable === false || busy">
                        <label>Date<input class="form-control form-control-sm" v-model="editor.values.date" type="date" required></label>
                        <label>Type<select class="form-select form-select-sm" v-model="editor.values.type"><option v-for="type in editor.kind === 'events' ? eventTypes : ['Credit','Debit']" :key="type">{{ type }}</option></select></label>
                        <template v-if="editor.kind === 'events'">
                            <label>Title<input class="form-control form-control-sm" v-model="editor.values.title" required></label>
                            <label>Description<textarea class="form-control form-control-sm" v-model="editor.values.description"></textarea></label>
                            <label>Repeat<select class="form-select form-select-sm" v-model="editor.values.repeat_this"><option>Once</option><option>Daily</option><option>Monthly</option><option>Yearly</option></select></label>
                        </template>
                        <template v-else>
                            <label>Account<input class="form-control form-control-sm" v-model="editor.values.bank" list="account-options" maxlength="20" required></label>
                            <datalist id="account-options"><option v-for="name in accounts" :key="name" :value="name"></option></datalist>
                            <label>Amount (INR)<input class="form-control form-control-sm" v-model.number="editor.values.amount" type="number" min="0.01" step="0.01" required></label>
                            <label>Particular<input class="form-control form-control-sm" v-model="editor.values.perticular_type" list="category-options" required></label>
                            <datalist id="category-options"><option v-for="name in categories" :key="name" :value="name"></option></datalist>
                            <label>Description<input class="form-control form-control-sm" v-model="editor.values.perticular" required></label>
                            <label class="checkbox"><input class="form-check-input" v-model="editor.values.karaz" type="checkbox">Karaz (loan)</label>
                            <label v-if="editor.values.karaz">Person<input class="form-control form-control-sm" v-model="editor.values.karaz_user" list="people-options" required></label>
                            <datalist id="people-options"><option v-for="name in people" :key="name" :value="name"></option></datalist>
                        </template>
                    </fieldset>
                    <div class="actions"><button type="button" class="btn btn-sm btn-outline-purple" @click="editor = null">{{ editor.values.editable === false ? 'Close' : 'Cancel' }}</button><button v-if="editor.values.editable !== false" class="btn btn-sm btn-purple" :disabled="busy">Save</button></div>
                </form>
            </section>
        </div>
    </div>
</template>
