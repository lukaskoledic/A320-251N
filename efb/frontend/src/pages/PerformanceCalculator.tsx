import '../index.css'
import { useWebSocket, useDataref } from '../ws-client'

export default function PerformanceCalculatorPage({ language }: { language: 'en' | 'es' | 'fr' | 'de' }) {
    const LABELS: Record<'en' | 'es' | 'fr' | 'de', { title: string; comingSoon: string }> = {
        en: { title: 'Performance Calculator', comingSoon: 'Performance calculator — calculations coming soon.' },
        es: { title: 'Calculadora de Rendimiento', comingSoon: 'Calculadora de rendimiento — cálculos pronto disponibles.' },
        fr: { title: 'Calculateur de Performance', comingSoon: 'Calculateur de performance — calculs bientôt disponibles.' },
        de: { title: 'Leistungsrechner', comingSoon: 'Leistungsrechner — Berechnungen bald verfügbar.' },
    }

    const t = LABELS[language]

    const { connected } = useWebSocket()
    const altitude = useDataref('sim/cockpit/position/altitude', { rate_hz: 2 })

    return (
        <div className="efb-box efb-animate">
            <h1 className="page-title">{t.title}</h1>
            <p style={{ textAlign: 'center', marginTop: 12 }}>{t.comingSoon}</p>
            <div style={{ textAlign: 'center', marginTop: 24, gap: 10, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                <p style={{ margin: 0 }}>Connection: {connected ? 'Online' : 'Offline'}</p>
                <p style={{ margin: 0 }}>Altitude: {altitude.value !== null ? altitude.value.toFixed(0) + ' ft' : '—'}</p>
            </div>
        </div>
    )
}
