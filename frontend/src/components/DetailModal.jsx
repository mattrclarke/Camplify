import { useState } from 'react'
import { createBooking } from '../api'
import Messages from './Messages'

function CloseButton({ onClick }) {
  return (
    <button onClick={onClick} className="absolute top-4 right-4 text-gray-400 hover:text-gray-600">
      <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
      </svg>
    </button>
  )
}

function BookingForm({ listing, token, onClose }) {
  const tomorrow = new Date(Date.now() + 86400000).toISOString().split('T')[0]
  const nextWeek = new Date(Date.now() + 86400000 * 8).toISOString().split('T')[0]

  const [startDate, setStartDate] = useState(tomorrow)
  const [endDate, setEndDate] = useState(nextWeek)
  const [error, setError] = useState('')
  const [success, setSuccess] = useState(false)
  const [loading, setLoading] = useState(false)

  const days = Math.ceil((new Date(endDate) - new Date(startDate)) / 86400000)
  const total = days > 0 ? (days * listing.price_per_day).toFixed(2) : null

  async function handleSubmit(e) {
    e.preventDefault()
    setError('')
    setLoading(true)
    try {
      await createBooking(token, listing.id, startDate, endDate)
      setSuccess(true)
      setTimeout(onClose, 2000)
    } catch (err) {
      setError(err.message || 'Connection failed. Is the API running?')
    } finally {
      setLoading(false)
    }
  }

  if (success) {
    return (
      <div className="bg-gray-50 rounded-xl p-5 text-center">
        <svg className="mx-auto w-10 h-10 text-brand-600 mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={2}
            d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"
          />
        </svg>
        <p className="font-medium text-gray-900">Booking request sent!</p>
        <p className="text-sm text-gray-500 mt-1">The owner will confirm or reject your request.</p>
      </div>
    )
  }

  return (
    <div className="bg-gray-50 rounded-xl p-5">
      <div className="flex justify-between items-center mb-4">
        <p className="text-sm font-medium text-gray-700">Book this RV</p>
        <p className="text-lg font-bold text-brand-700">
          ${parseFloat(listing.price_per_day).toFixed(2)}
          <span className="text-sm font-normal text-gray-500">/day</span>
        </p>
      </div>
      <form onSubmit={handleSubmit} className="space-y-3">
        <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="block text-xs font-medium text-gray-500 mb-1">Check in</label>
            <input
              type="date"
              required
              min={tomorrow}
              value={startDate}
              onChange={(e) => setStartDate(e.target.value)}
              className="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-brand-500 focus:border-brand-500 outline-none"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-gray-500 mb-1">Check out</label>
            <input
              type="date"
              required
              min={tomorrow}
              value={endDate}
              onChange={(e) => setEndDate(e.target.value)}
              className="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-brand-500 focus:border-brand-500 outline-none"
            />
          </div>
        </div>
        {total && days > 0 && (
          <p className="text-sm text-gray-600 text-right">
            {days} night{days === 1 ? '' : 's'} × ${parseFloat(listing.price_per_day).toFixed(0)} =
            ${total}
          </p>
        )}
        {error && <p className="text-red-500 text-sm">{error}</p>}
        <button
          type="submit"
          disabled={loading}
          className="w-full bg-brand-600 text-white py-2.5 rounded-lg font-medium hover:bg-brand-700 transition disabled:opacity-60"
        >
          {loading ? 'Submitting...' : 'Request to book'}
        </button>
      </form>
    </div>
  )
}

export default function DetailModal({ listing, token, currentUser, onClose, onLoginRequired }) {
  const isOwner = currentUser && currentUser.id === listing.user_id

  return (
    <div className="fixed inset-0 z-50 overflow-y-auto">
      <div className="flex items-center justify-center min-h-screen px-4">
        <div className="fixed inset-0 bg-black/50" onClick={onClose} />
        <div className="relative bg-white rounded-2xl shadow-xl max-w-lg w-full p-6 fade-in">
          <CloseButton onClick={onClose} />
          <h3 className="text-2xl font-bold text-gray-900 mb-2 pr-8">{listing.title}</h3>
          <div className="flex items-center gap-1 text-sm text-gray-500 mb-4">
            <svg className="w-4 h-4 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"
              />
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"
              />
            </svg>
            {listing.location}
          </div>
          <p className="text-gray-700 mb-6 leading-relaxed">{listing.description}</p>

          {!token ? (
            <div className="bg-gray-50 rounded-xl p-4 flex justify-between items-center">
              <div>
                <p className="text-sm text-gray-500">Price per day</p>
                <p className="text-2xl font-bold text-brand-700">
                  ${parseFloat(listing.price_per_day).toFixed(2)}
                </p>
              </div>
              <button
                onClick={onLoginRequired}
                className="bg-brand-600 text-white px-6 py-2.5 rounded-lg font-medium hover:bg-brand-700 transition"
              >
                Log in to book
              </button>
            </div>
          ) : isOwner ? (
            <div className="bg-gray-50 rounded-xl p-4 text-center">
              <p className="text-sm text-gray-500">This is your listing</p>
              <p className="text-2xl font-bold text-brand-700 mt-1">
                ${parseFloat(listing.price_per_day).toFixed(2)}
                <span className="text-sm font-normal text-gray-500">/day</span>
              </p>
            </div>
          ) : (
            <BookingForm listing={listing} token={token} onClose={onClose} />
          )}

          {token && currentUser && (
            <Messages token={token} listingId={listing.id} currentUser={currentUser} />
          )}
        </div>
      </div>
    </div>
  )
}
