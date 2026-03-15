import { useState, useEffect, useCallback } from 'react'
import { getBookings, confirmBooking, rejectBooking } from '../api'

const STATUS_COLORS = {
  pending: 'bg-amber-100 text-amber-800',
  confirmed: 'bg-green-100 text-green-800',
  rejected: 'bg-red-100 text-red-800',
}

export default function BookingsView({ token, currentUser, onBack }) {
  const [bookings, setBookings] = useState([])
  const [status, setStatus] = useState('loading')

  const fetchBookings = useCallback(async () => {
    setStatus('loading')
    try {
      const data = await getBookings(token)
      setBookings(data)
      setStatus(data.length === 0 ? 'empty' : 'success')
    } catch {
      setStatus('error')
    }
  }, [token])

  useEffect(() => {
    fetchBookings()
  }, [fetchBookings])

  async function handleConfirm(bookingId) {
    try {
      await confirmBooking(token, bookingId)
      fetchBookings()
    } catch {}
  }

  async function handleReject(bookingId) {
    try {
      await rejectBooking(token, bookingId)
      fetchBookings()
    } catch {}
  }

  return (
    <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
      <div className="flex justify-between items-center mb-8">
        <h2 className="text-2xl font-bold text-gray-900">My Bookings</h2>
        <button
          onClick={onBack}
          className="text-sm font-medium text-brand-600 hover:text-brand-700 transition"
        >
          ← Browse RVs
        </button>
      </div>

      {status === 'loading' && (
        <div className="text-center py-20">
          <div className="inline-block h-8 w-8 animate-spin rounded-full border-4 border-brand-600 border-r-transparent" />
          <p className="mt-4 text-gray-500">Loading bookings...</p>
        </div>
      )}

      {status === 'empty' && (
        <div className="text-center py-20">
          <svg className="mx-auto h-16 w-16 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={1.5}
              d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"
            />
          </svg>
          <h3 className="mt-4 text-lg font-medium text-gray-900">No bookings yet</h3>
          <p className="mt-2 text-gray-500">Book an RV to see your trips here.</p>
          <button onClick={onBack} className="mt-4 text-sm text-brand-600 hover:underline">
            Browse RVs
          </button>
        </div>
      )}

      {status === 'error' && (
        <div className="text-center py-20">
          <p className="text-red-500 font-medium">Failed to load bookings.</p>
          <button onClick={fetchBookings} className="mt-4 text-sm text-brand-600 hover:underline">
            Try again
          </button>
        </div>
      )}

      {status === 'success' && (
        <div className="space-y-4">
          {bookings.map((b) => {
            const isOwnerListing = b.user_id !== currentUser.id
            const statusLabel = b.status.charAt(0).toUpperCase() + b.status.slice(1)
            return (
              <div key={b.id} className="fade-in bg-white rounded-xl shadow-sm border border-gray-200 p-5">
                <div className="flex justify-between items-start">
                  <div>
                    <h3 className="font-semibold text-gray-900">{b.listing.title}</h3>
                    <p className="text-sm text-gray-500 mt-1">
                      {b.listing.location} • ${b.listing.price_per_day}/day
                    </p>
                  </div>
                  <span
                    className={`text-xs font-medium px-2 py-1 rounded-full ${STATUS_COLORS[b.status]}`}
                  >
                    {statusLabel}
                  </span>
                </div>
                <p className="text-sm text-gray-600 mt-2">
                  {b.start_date} → {b.end_date}
                </p>
                <p className="text-xs text-gray-500 mt-1">
                  {isOwnerListing ? 'Booking request on your listing' : 'Your booking request'}
                </p>
                {isOwnerListing && b.status === 'pending' && (
                  <div className="flex gap-2 mt-3">
                    <button
                      onClick={() => handleConfirm(b.id)}
                      className="flex-1 text-sm font-medium bg-brand-600 text-white py-2 rounded-lg hover:bg-brand-700 transition"
                    >
                      Confirm
                    </button>
                    <button
                      onClick={() => handleReject(b.id)}
                      className="flex-1 text-sm font-medium bg-gray-200 text-gray-700 py-2 rounded-lg hover:bg-gray-300 transition"
                    >
                      Reject
                    </button>
                  </div>
                )}
              </div>
            )
          })}
        </div>
      )}
    </main>
  )
}
