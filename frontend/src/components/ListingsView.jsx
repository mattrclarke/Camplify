import ListingCard from './ListingCard'

const GRADIENTS = [
  'from-emerald-400 to-teal-500',
  'from-blue-400 to-indigo-500',
  'from-amber-400 to-orange-500',
  'from-rose-400 to-pink-500',
  'from-violet-400 to-purple-500',
]

export default function ListingsView({ listings, status, onRetry, onCardClick }) {
  return (
    <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
      <div className="flex justify-between items-center mb-8">
        <h2 className="text-2xl font-bold text-gray-900">Available RVs</h2>
        {status === 'success' && (
          <span className="text-sm text-gray-500">
            {listings.length} listing{listings.length === 1 ? '' : 's'}
          </span>
        )}
      </div>

      {status === 'loading' && (
        <div className="text-center py-20">
          <div className="inline-block h-8 w-8 animate-spin rounded-full border-4 border-brand-600 border-r-transparent" />
          <p className="mt-4 text-gray-500">Loading listings...</p>
        </div>
      )}

      {status === 'empty' && (
        <div className="text-center py-20">
          <svg className="mx-auto h-16 w-16 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={1.5}
              d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"
            />
          </svg>
          <h3 className="mt-4 text-lg font-medium text-gray-900">No listings yet</h3>
          <p className="mt-2 text-gray-500">Be the first to list your RV!</p>
        </div>
      )}

      {status === 'error' && (
        <div className="text-center py-20">
          <p className="text-red-500 font-medium">
            Failed to load listings. Is the API running on localhost:3000?
          </p>
          <button onClick={onRetry} className="mt-4 text-sm text-brand-600 hover:underline">
            Try again
          </button>
        </div>
      )}

      {status === 'success' && (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {listings.map((listing, i) => (
            <ListingCard
              key={listing.id}
              listing={listing}
              gradient={GRADIENTS[i % GRADIENTS.length]}
              delay={i * 0.05}
              onClick={() => onCardClick(listing)}
            />
          ))}
        </div>
      )}
    </main>
  )
}
