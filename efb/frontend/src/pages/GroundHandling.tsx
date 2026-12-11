import '../index.css'
import {useDataref, useWebSocket} from "../ws-client";

export function useGroundHandlingDatarefs() {
  const { getDataref, connected } = useWebSocket()

  const datarefs = {
    jetway: getDataref('sim/cockpit/switches/jetway_drive_ratio'),
    gpu: getDataref('sim/cockpit/electrical/gpu_connected_ratio'),
    asu: getDataref('sim/cockpit/switches/air_start_unit'),
    catering: getDataref('sim/cockpit/switches/catering_truck_connected'),
    parkingBrake: getDataref('sim/cockpit/wheel/brake_parking_ratio'),
  }

  return {
    connected,
    jetway: datarefs.jetway?.value ?? null,
    gpu: datarefs.gpu?.value ?? null,
    asu: datarefs.asu?.value ?? null,
    catering: datarefs.catering?.value ?? null,
    parkingBrake: datarefs.parkingBrake?.value ?? null,
  }
}

export default function GroundHandlingPage({ language }: { language: 'en' | 'es' | 'fr' | 'de' }) {
  const LABELS: Record<'en' | 'es' | 'fr' | 'de', { title: string; comingSoon: string }> = {
    en: { title: 'Ground Handling', comingSoon: 'Ground handling page — services coming soon.' },
    es: { title: 'Manejo en Tierra', comingSoon: 'Página de manejo en tierra — servicios pronto disponibles.' },
    fr: { title: 'Handling au Sol', comingSoon: 'Page de handling au sol — services bientôt disponibles.' },
    de: { title: 'Bodenabfertigung', comingSoon: 'Seite für Bodenabfertigung — Dienstleistungen bald verfügbar.' },
  }

  const t = LABELS[language]

  const { connected } = useWebSocket()
  const brake = useDataref('sim/cockpit2/controls/parking_brake_ratio', { rate_hz: 2 })
  const catering = useDataref('sim/cockpit/switches/catering_truck_connected', { rate_hz: 2 })
  const asu = useDataref('sim/cockpit/switches/air_start_unit', { rate_hz: 2 })
  const gpu = useDataref('sim/cockpit/electrical/gpu_connected_ratio', { rate_hz: 2 })
  const jetway = useDataref('sim/cockpit/switches/jetway_drive_ratio', { rate_hz: 2 })
  const groundspeed = useDataref ('sim/flightmodel/position/groundspeed', { rate_hz: 2 })

  return (
    <div className="efb-box efb-animate">
      <h1 className="page-title">{t.title}</h1>
      <p style={{ textAlign: 'center', marginTop: 12 }}>{t.comingSoon}</p>
      <div style={{ textAlign: 'center', marginTop: 24, gap: 10, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <p style={{ margin: 0 }}>Connection: {connected ? 'Online' : 'Offline'}</p>
        <p style={{ margin: 0 }}>Parking brake: {brake.value !== null ? (brake.value * 100).toFixed(0) + '%' : '—'}</p>
        <p style={{ margin: 0 }}>Catering: {catering.value !== null ? (catering.value * 100).toFixed(0) + '%' : '-'}</p>
        <p style={{ margin: 0 }}>ASU: {asu.value !== null ? (asu.value * 100).toFixed(0) + '%' : '-'}</p>
        <p style={{ margin: 0 }}>GPU: {gpu.value !== null ? (gpu.value * 100).toFixed(0) + '%' : '-'}</p>
        <p style={{ margin: 0 }}>Jetway: {jetway.value !== null ? (jetway.value * 100).toFixed(0) + '%' : '-'}</p>
        <p style={{ margin: 0 }}>GroundSpeed: {groundspeed.value !== null ? (groundspeed.value * 100).toFixed(0) + '%' : '-'}</p>
      </div>
    </div>
  )
}
