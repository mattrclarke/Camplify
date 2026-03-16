import { useState, useEffect, useRef, useCallback } from 'react'
import { getMessages, sendMessage } from '../api'

export default function Messages({ token, listingId, currentUser }) {
  const [messages, setMessages] = useState([])
  const [content, setContent] = useState('')
  const [loading, setLoading] = useState(true)
  const [sending, setSending] = useState(false)
  const [error, setError] = useState('')
  const bottomRef = useRef(null)

  const fetchMessages = useCallback(async () => {
    try {
      const data = await getMessages(token, listingId)
      setMessages(data)
      setLoading(false)
    } catch {
      setLoading(false)
    }
  }, [token, listingId])

  useEffect(() => {
    fetchMessages()
    const interval = setInterval(fetchMessages, 5000)
    return () => clearInterval(interval)
  }, [fetchMessages])

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [messages])

  async function handleSend(e) {
    e.preventDefault()
    if (!content.trim()) return
    setError('')
    setSending(true)
    try {
      await sendMessage(token, listingId, content.trim())
      setContent('')
      fetchMessages()
    } catch (err) {
      setError(err.message)
    } finally {
      setSending(false)
    }
  }

  return (
    <div className="bg-gray-50 rounded-xl p-4 mt-4">
      <h4 className="text-sm font-semibold text-gray-700 mb-3 flex items-center gap-1.5">
        <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={2}
            d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"
          />
        </svg>
        Messages
      </h4>

      <div className="max-h-48 overflow-y-auto space-y-2 mb-3">
        {loading && (
          <p className="text-xs text-gray-400 text-center py-4">Loading messages...</p>
        )}
        {!loading && messages.length === 0 && (
          <p className="text-xs text-gray-400 text-center py-4">
            No messages yet. Start the conversation!
          </p>
        )}
        {messages.map((msg) => {
          const isMe = msg.user_id === currentUser.id
          return (
            <div key={msg.id} className={`flex ${isMe ? 'justify-end' : 'justify-start'}`}>
              <div
                className={`max-w-[75%] rounded-lg px-3 py-2 ${
                  isMe
                    ? 'bg-brand-600 text-white'
                    : 'bg-white border border-gray-200 text-gray-800'
                }`}
              >
                {!isMe && (
                  <p className="text-xs font-medium text-brand-700 mb-0.5">{msg.sender_name}</p>
                )}
                <p className="text-sm">{msg.content}</p>
                <p
                  className={`text-[10px] mt-1 ${
                    isMe ? 'text-brand-100' : 'text-gray-400'
                  }`}
                >
                  {new Date(msg.created_at).toLocaleTimeString([], {
                    hour: '2-digit',
                    minute: '2-digit',
                  })}
                </p>
              </div>
            </div>
          )
        })}
        <div ref={bottomRef} />
      </div>

      {error && <p className="text-red-500 text-xs mb-2">{error}</p>}

      <form onSubmit={handleSend} className="flex gap-2">
        <input
          type="text"
          value={content}
          onChange={(e) => setContent(e.target.value)}
          placeholder="Type a message..."
          className="flex-1 px-3 py-2 text-sm border border-gray-300 rounded-lg focus:ring-2 focus:ring-brand-500 focus:border-brand-500 outline-none"
        />
        <button
          type="submit"
          disabled={sending || !content.trim()}
          className="bg-brand-600 text-white px-4 py-2 rounded-lg text-sm font-medium hover:bg-brand-700 transition disabled:opacity-60"
        >
          {sending ? '...' : 'Send'}
        </button>
      </form>
    </div>
  )
}
