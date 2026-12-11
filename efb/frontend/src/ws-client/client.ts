import type {
  ClientToServerMessage,
  DatarefState,
  ServerToClientMessage,
  WebSocketClientConfig,
  WebSocketClientState,
} from "./types"

const DEFAULT_URL = "ws://127.0.0.1:8087"
const DEFAULT_RECONNECT_BASE_DELAY = 1000
const DEFAULT_MAX_RECONNECT_ATTEMPTS = 10

type MessageHandler = (message: ServerToClientMessage) => void
type StateChangeHandler = (state: WebSocketClientState) => void
type ErrorHandler = (error: Event) => void

export class WebSocketClient {
  private url: string
  private reconnect: boolean
  private maxReconnectAttempts: number
  private reconnectBaseDelay: number

  private socket: WebSocket | null = null
  private reconnectAttempts = 0
  private reconnectTimer: number | null = null
  private shouldReconnect = true

  private messageHandlers: Set<MessageHandler> = new Set()
  private stateChangeHandlers: Set<StateChangeHandler> = new Set()
  private errorHandlers: Set<ErrorHandler> = new Set()

  private connected = false
  private connecting = false
  private error: string | null = null
  private datarefs: Map<string, DatarefState> = new Map()

  constructor(config: WebSocketClientConfig = {}) {
    this.url = config.url ?? DEFAULT_URL
    this.reconnect = config.reconnect ?? true
    this.maxReconnectAttempts = config.maxReconnectAttempts ?? DEFAULT_MAX_RECONNECT_ATTEMPTS
    this.reconnectBaseDelay = config.reconnectBaseDelay ?? DEFAULT_RECONNECT_BASE_DELAY
  }

  get state(): WebSocketClientState {
    return {
      connected: this.connected,
      connecting: this.connecting,
      url: this.url,
      error: this.error,
      datarefs: new Map(this.datarefs),
    }
  }

  connect(): void {
    if (this.socket?.readyState === WebSocket.OPEN || this.connecting) {
      return
    }

    this.connecting = true
    this.error = null
    this.notifyStateChange()

    try {
      this.socket = new WebSocket(this.url)
    } catch (err) {
      this.connecting = false
      this.error = err instanceof Error ? err.message : "Failed to create WebSocket"
      this.notifyStateChange()
      this.scheduleReconnect()
      return
    }

    this.socket.onopen = () => {
      this.connected = true
      this.connecting = false
      this.error = null
      this.reconnectAttempts = 0
      this.shouldReconnect = true
      this.notifyStateChange()
    }

    this.socket.onmessage = (event: MessageEvent) => {
      try {
        const message = JSON.parse(event.data) as ServerToClientMessage
        this.handleMessage(message)
      } catch {
        // Ignore malformed messages
      }
    }

    this.socket.onerror = (event: Event) => {
      this.error = "WebSocket error"
      this.notifyError(event)
      this.notifyStateChange()
    }

    this.socket.onclose = () => {
      this.connected = false
      this.connecting = false
      this.socket = null
      this.notifyStateChange()
      this.scheduleReconnect()
    }
  }

  disconnect(): void {
    this.shouldReconnect = false
    if (this.reconnectTimer !== null) {
      clearTimeout(this.reconnectTimer)
      this.reconnectTimer = null
    }
    if (this.socket) {
      this.socket.close()
      this.socket = null
    }
    this.connected = false
    this.connecting = false
    this.notifyStateChange()
  }

  send(message: ClientToServerMessage): boolean {
    if (!this.socket || this.socket.readyState !== WebSocket.OPEN) {
      return false
    }
    this.socket.send(JSON.stringify(message))
    return true
  }

  subscribe(dataref: string, rate_hz = 4): boolean {
    return this.send({ type: "subscribe", dataref, rate_hz })
  }

  unsubscribe(dataref: string): boolean {
    return this.send({ type: "unsubscribe", dataref })
  }

  set(dataref: string, value: number): boolean {
    return this.send({ type: "set", dataref, value })
  }

  getDataref(dataref: string): DatarefState | undefined {
    return this.datarefs.get(dataref)
  }

  onMessage(handler: MessageHandler): () => void {
    this.messageHandlers.add(handler)
    return () => this.messageHandlers.delete(handler)
  }

  onStateChange(handler: StateChangeHandler): () => void {
    this.stateChangeHandlers.add(handler)
    return () => this.stateChangeHandlers.delete(handler)
  }

  onError(handler: ErrorHandler): () => void {
    this.errorHandlers.add(handler)
    return () => this.errorHandlers.delete(handler)
  }

  private handleMessage(message: ServerToClientMessage): void {
    if (message.type === "dataref") {
      this.datarefs.set(message.dataref, {
        dataref: message.dataref,
        value: message.value,
        timestamp_ms: message.timestamp_ms,
        subscribed: true,
        rate_hz: 0,
      })
    }
    this.messageHandlers.forEach((handler) => handler(message))
  }

  private notifyStateChange(): void {
    const state = this.state
    this.stateChangeHandlers.forEach((handler) => handler(state))
  }

  private notifyError(event: Event): void {
    this.errorHandlers.forEach((handler) => handler(event))
  }

  private scheduleReconnect(): void {
    if (!this.reconnect || !this.shouldReconnect) {
      return
    }
    if (this.reconnectAttempts >= this.maxReconnectAttempts) {
      this.error = "Max reconnect attempts reached"
      this.notifyStateChange()
      return
    }

    this.reconnectAttempts++
    const delay = this.reconnectBaseDelay * Math.pow(2, this.reconnectAttempts - 1)

    if (this.reconnectTimer !== null) {
      clearTimeout(this.reconnectTimer)
    }
    this.reconnectTimer = window.setTimeout(() => {
      this.connect()
    }, delay)
  }
}
