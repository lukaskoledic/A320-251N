import { createContext, useContext, useEffect, useMemo, useState, useCallback } from "react"
import type {
  ClientToServerMessage,
  WebSocketClientState,
} from "./types"
import { WebSocketClient } from "./client"

const WsContext = createContext<{
  client: WebSocketClient
  state: WebSocketClientState
  send: (message: ClientToServerMessage) => void
  subscribe: (dataref: string, rate_hz?: number) => void
  unsubscribe: (dataref: string) => void
  setDataref: (dataref: string, value: number) => void
} | null>(null)

export function useWebSocketContext() {
  const context = useContext(WsContext)
  if (!context) {
    throw new Error("useWebSocketContext must be used within a WsProvider")
  }
  return context
}

export interface WsProviderProps {
  children: React.ReactNode
  url?: string
  reconnect?: boolean
}

export function WsProvider({ children, url, reconnect }: WsProviderProps) {
  const [state, setState] = useState<WebSocketClientState>({
    connected: false,
    connecting: false,
    url: url ?? "ws://127.0.0.1:8087",
    error: null,
    datarefs: new Map(),
  })

  const client = useMemo(
    () =>
      new WebSocketClient({
        url: url ?? "ws://127.0.0.1:8087",
        reconnect: reconnect ?? true,
      }),
    [url, reconnect]
  )

  const handleStateChange = useCallback((newState: WebSocketClientState) => {
    setState(newState)
  }, [])

  const handleMessage = useCallback(() => {
    setState((prev) => ({ ...prev, datarefs: new Map(client.state.datarefs) }));
  }, [client])

  useEffect(() => {
    const unsubscribeState = client.onStateChange(handleStateChange)
    const unsubscribeMessage = client.onMessage(handleMessage)

    client.connect()

    return () => {
      unsubscribeState()
      unsubscribeMessage()
      client.disconnect()
    }
  }, [client, handleStateChange, handleMessage])

  const send = useCallback((message: ClientToServerMessage) => {
    client.send(message)
  }, [client])

  const subscribe = useCallback(
    (dataref: string, rate_hz?: number) => {
      client.subscribe(dataref, rate_hz)
    },
    [client]
  )

  const unsubscribe = useCallback((dataref: string) => {
    client.unsubscribe(dataref)
  }, [client])

  const setDataref = useCallback((dataref: string, value: number) => {
    client.set(dataref, value)
  }, [client])

  const value = {
    client,
    state,
    send,
    subscribe,
    unsubscribe,
    setDataref,
  }

  return <WsContext.Provider value={value}>{children}</WsContext.Provider>
}

export interface UseDatarefOptions {
  rate_hz?: number
}

export function useDataref(dataref: string, options: UseDatarefOptions = {}) {
  const { state, subscribe, unsubscribe } = useWebSocketContext()
  const [value, setValue] = useState<number | null>(null)
  const [timestamp, setTimestamp] = useState<number | null>(null)

  useEffect(() => {
    const datarefState = state.datarefs.get(dataref)
    if (datarefState) {
      setValue(datarefState.value)
      setTimestamp(datarefState.timestamp_ms)
    }

    subscribe(dataref, options.rate_hz)

    return () => {
      unsubscribe(dataref)
    }
  }, [dataref, options.rate_hz, state, subscribe, unsubscribe])

  return {
    value,
    timestamp_ms: timestamp,
    subscribed: state.datarefs.has(dataref),
    connected: state.connected,
    error: state.error,
  }
}

export function useWebSocket() {
  const { state, send, subscribe, unsubscribe, setDataref } = useWebSocketContext()
  return {
    connected: state.connected,
    connecting: state.connecting,
    error: state.error,
    url: state.url,
    send,
    subscribe,
    unsubscribe,
    set: setDataref,
    getDataref: (dataref: string) => state.datarefs.get(dataref),
  }
}
