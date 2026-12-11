import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App'
import { WsProvider } from './ws-client'

const rootElement = document.getElementById('root')

if (!rootElement) {
    throw new Error('Unable to mount app: #root element not found')
}

createRoot(rootElement).render(
    <WsProvider>
        <App />
    </WsProvider>
)
