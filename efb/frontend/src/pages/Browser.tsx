import '../index.css'
import { useWebSocket } from '../ws-client'

export default function BrowserPage({ language }: { language: 'en' | 'es' | 'fr' | 'de' }) {
    const LABELS: Record<'en' | 'es' | 'fr' | 'de', { title: string; comingSoon: string }> = {
        en: { title: 'Browser', comingSoon: 'Browser - search engine coming soon.' },
        es: { title: 'Navegador', comingSoon: 'Navegador - buscador disponible próximamente.' },
        fr: { title: 'Navigateur', comingSoon: 'Navigateur - moteur de recherche disponible prochainement.' },
        de: { title: 'Browser', comingSoon: 'Browser - Suchmaschine bald verfügbar.' },
    }

    const t = LABELS[language]

    const { connected } = useWebSocket()
    {/* const altitude = useDataref('sim/cockpit/position/altitude', { rate_hz: 2 }) */}

    return (
        <div className="efb-box efb-animate">
            <h1 className="page-title">{t.title}</h1>
            <p style={{ textAlign: 'center', marginTop: 12 }}>{t.comingSoon}</p>
            <div style={{ textAlign: 'center', marginTop: 24, gap: 10, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                <p style={{ margin: 0 }}>Connection: {connected ? 'Online' : 'Offline'}</p>
                {/* <p>Altitude: {altitude.value !== null ? altitude.value.toFixed(0) + ' ft' : '—'}</p> */}
            </div>
        </div>
    )
}
