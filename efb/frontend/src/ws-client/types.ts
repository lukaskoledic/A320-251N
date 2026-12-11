export type WebSocketMessageType = "subscribe" | "unsubscribe" | "set" | "dataref" | "error"

export interface SubscribeMessage {
  type: "subscribe"
  dataref: string
  rate_hz?: number
}

export interface UnsubscribeMessage {
  type: "unsubscribe"
  dataref: string
}

export interface SetMessage {
  type: "set"
  dataref: string
  value: number
}

export interface DatarefMessage {
  type: "dataref"
  dataref: string
  value: number
  timestamp_ms: number
}

export interface ErrorMessage {
  type: "error"
  message: string
}

export type ClientToServerMessage = SubscribeMessage | UnsubscribeMessage | SetMessage
export type ServerToClientMessage = DatarefMessage | ErrorMessage

export interface DatarefState {
  dataref: string
  value: number
  timestamp_ms: number
  subscribed: boolean
  rate_hz: number
}

export interface WebSocketClientState {
  connected: boolean
  connecting: boolean
  url: string
  error: string | null
  datarefs: Map<string, DatarefState>
}

export interface WebSocketClientConfig {
  url?: string
  reconnect?: boolean
  maxReconnectAttempts?: number
  reconnectBaseDelay?: number
}
