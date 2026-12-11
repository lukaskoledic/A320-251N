import { useEffect, useState } from 'react'
import './index.css'
import './index_dark.css'
import { HugeiconsIcon } from '@hugeicons/react'
import {
    CancelCircleIcon,
    ArrowLeft01Icon,
    CircleIcon,
    BatteryFullIcon,
    Wifi01Icon,
    WifiOffIcon,
    CellularNetworkIcon,
    CellularNetworkOfflineIcon,
    Settings01Icon,
    Bluetooth,
    BluetoothOffIcon,
    Calculator,
    TruckIcon,
    ArcBrowserIcon,
} from '@hugeicons/core-free-icons'

import SystemSettingsPage from './pages/SystemSettings'
import GroundHandlingPage from './pages/GroundHandling'
import PerformanceCalculatorPage from './pages/PerformanceCalculator'
import BrowserPage from './pages/Browser'

type Page = 'home' | 'groundHandling' | 'performanceCalculator' | 'settings' | 'browser'
type Language = 'en' | 'es' | 'fr' | 'de'

const HOME_LABELS: Record<Language, string> = {
    en: 'Arrival / Destination',
    es: 'Llegada / Destino',
    fr: 'Arrivée / Destination',
    de: 'Ankunft / Ziel',
}

function App() {
    const [currentPage, setCurrentPage] = useState<Page>('home')
    const [timeStr, setTimeStr] = useState<string>('')
    const [dateStr, setDateStr] = useState<string>('')
    const [wifi, setWifi] = useState(true)
    const [bluetooth, setBluetooth] = useState(true)
    const [nightMode, setNightMode] = useState(false)
    const [brightness, setBrightness] = useState(80)
    const [volume, setVolume] = useState(60)
    const [airplaneMode, setAirplaneMode] = useState(false)
    const [language, setLanguage] = useState<Language>('en')
    const [battery, setBattery] = useState(100)

    const cycleLanguage = (): void => {
        const order: Language[] = ['en', 'es', 'fr', 'de']
        const currentIndex = order.indexOf(language)
        const nextIndex = (currentIndex + 1) % order.length
        setLanguage(order[nextIndex] as Language)
    }

    useEffect(() => {
        const updateClock = (): void => {
            const now = new Date()
            const hh = String(now.getHours()).padStart(2, '0')
            const mm = String(now.getMinutes()).padStart(2, '0')
            const ampm = now.getHours() >= 12 ? 'PM' : 'AM'
            setTimeStr(`${hh}:${mm} ${ampm}`)

            const month = now.toLocaleString('default', { month: 'short' })
            const day = now.getDate()
            const year = now.getFullYear()
            const weekday = now.toLocaleString('default', { weekday: 'short' })
            setDateStr(`${weekday} ${month} ${day} ${year}`)
        }

        updateClock()
        const timer = setInterval(updateClock, 1000)
        return (): void => clearInterval(timer)
    }, [])

    useEffect(() => {
        const drainBattery = (): void => {
            setBattery((prev): number => {
                if (prev <= 0) return 0
                const next = prev * 0.997
                return next < 0.05 ? 0 : next
            })
        }

        const batteryTimer = setInterval(drainBattery, 60000)
        return (): void => clearInterval(batteryTimer)
    }, [])

    useEffect(() => {
        const root = document.querySelector('.efb-app')
        const body = document.body
        if (nightMode) {
            root?.classList.add('dark')
            body.classList.add('dark')
        } else {
            root?.classList.remove('dark')
            body.classList.remove('dark')
        }
    }, [nightMode])

    const wifiActive = wifi && !airplaneMode
    const btActive = bluetooth && !airplaneMode

    const onBack = (): void => {
        setCurrentPage('home')
    }

    const onHome = (): void => {
        setCurrentPage('home')
    }

    const onClose = (): void => {
        setCurrentPage('home')
    }

    const onGoGroundHandling = (): void => {
        setCurrentPage('groundHandling')
    }

    const onGoPerformanceCalculator = (): void => {
        setCurrentPage('performanceCalculator')
    }

    const onGoBrowser = (): void => {
        setCurrentPage('browser')
    }

    const onToggleSettings = (): void => {
        setCurrentPage((prev): Page => (prev === 'settings' ? 'home' : 'settings'))
    }

    return (
        <div className={`efb-app${nightMode ? ' dark' : ''} efb-animate`}>
            <header className="top-status-strip">
                <div className="status-right">
                    <div className="battery-group">
                        <span className="battery-pct">{Math.floor(battery)}%</span>
                        <HugeiconsIcon icon={BatteryFullIcon} size={20} color="currentColor" strokeWidth={2} />
                    </div>
                    <HugeiconsIcon
                        icon={btActive ? Bluetooth : BluetoothOffIcon}
                        size={18}
                        style={{ color: btActive ? 'var(--efb-icon-active)' : 'var(--efb-icon-inactive)' }}
                        strokeWidth={2}
                    />
                    <HugeiconsIcon
                        icon={airplaneMode ? CellularNetworkOfflineIcon : CellularNetworkIcon}
                        size={18}
                        style={{ color: airplaneMode ? 'var(--efb-icon-inactive)' : 'var(--efb-icon-active)' }}
                        strokeWidth={2}
                    />
                    <HugeiconsIcon
                        icon={wifiActive ? Wifi01Icon : WifiOffIcon}
                        size={18}
                        style={{ color: wifiActive ? 'var(--efb-icon-active)' : 'var(--efb-icon-inactive)' }}
                        strokeWidth={2}
                    />
                    <div className="status-clock">
                        <span className="status-date">{dateStr}</span>
                        <span className="status-time">{timeStr}</span>
                    </div>
                </div>
            </header>

            <main className="efb-content">
                {currentPage === 'settings' ? (
                    <SystemSettingsPage
                        wifi={wifi}
                        setWifi={setWifi}
                        bluetooth={bluetooth}
                        setBluetooth={setBluetooth}
                        nightMode={nightMode}
                        setNightMode={setNightMode}
                        brightness={brightness}
                        setBrightness={setBrightness}
                        volume={volume}
                        setVolume={setVolume}
                        airplaneMode={airplaneMode}
                        setAirplaneMode={setAirplaneMode}
                        language={language}
                        setLanguage={cycleLanguage}
                    />
                ): currentPage === 'groundHandling'? (
                    <GroundHandlingPage language={language} />
                ): currentPage === 'performanceCalculator'? (
                    <PerformanceCalculatorPage language={language} />
                ): currentPage === 'browser'? (
                    <BrowserPage language={language} />
                ) : (
                    <div className="home-grid">
                        <div className="efb-box">{HOME_LABELS[language]}</div>
                    </div>
                )}
            </main>

            <div className="bottom-strip">
                <button className="strip-btn" onClick={onBack} aria-label="Back">
                    <HugeiconsIcon icon={ArrowLeft01Icon} size={22} color="currentColor" strokeWidth={1.75} />
                </button>
                <button className="strip-btn" onClick={onHome} aria-label="Home">
                    <HugeiconsIcon icon={CircleIcon} size={22} color="currentColor" strokeWidth={1.75} />
                </button>
                <button className="strip-btn" onClick={onClose} aria-label="Close">
                    <HugeiconsIcon icon={CancelCircleIcon} size={22} color="currentColor" strokeWidth={1.75} />
                </button>
                <button className="strip-btn" onClick={onGoGroundHandling} aria-label="Ground Handling">
                    <HugeiconsIcon icon={TruckIcon} size={22} color="currentColor" strokeWidth={1.75} />
                </button>
                <button className="strip-btn" onClick={onGoPerformanceCalculator} aria-label="Performance Calculator">
                    <HugeiconsIcon icon={Calculator} size={22} color="currentColor" strokeWidth={1.75} />
                </button>
                <button className="strip-btn" onClick={onGoBrowser} aria-label="Browser">
                    <HugeiconsIcon icon={ArcBrowserIcon} size={22} color="currentColor" strokeWidth={1.75} />
                </button>
                <button className="strip-btn" onClick={onToggleSettings} aria-label="Settings">
                    <HugeiconsIcon icon={Settings01Icon} size={22} color="currentColor" strokeWidth={1.75} />
                </button>
            </div>
        </div>
    )
}

export default App;
