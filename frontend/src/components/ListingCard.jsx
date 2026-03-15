export default function ListingCard({ listing, gradient, delay, onClick }) {
  return (
    <div
      className="fade-in bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden hover:shadow-md transition-shadow cursor-pointer"
      style={{ animationDelay: `${delay}s` }}
      onClick={onClick}
    >
      <div className={`h-40 bg-gradient-to-br ${gradient} flex items-center justify-center`}>
        <svg className="w-16 h-16 text-white/40" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={1.5}
            d="M8 7h8m-8 4h4m-2 4h6M5 20h14a2 2 0 002-2V6a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"
          />
        </svg>
      </div>

      <div className="p-5">
        <h3 className="font-semibold text-gray-900 text-lg mb-1 truncate">{listing.title}</h3>
        <div className="flex items-center gap-1 text-sm text-gray-500 mb-3">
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
        <p className="text-sm text-gray-600 mb-4 line-clamp-2">{listing.description}</p>
        <div className="flex justify-between items-center">
          <span className="text-lg font-bold text-brand-700">
            ${parseFloat(listing.price_per_day).toFixed(0)}
            <span className="text-sm font-normal text-gray-500">/day</span>
          </span>
          <span className="text-xs text-brand-600 font-medium bg-brand-50 px-2 py-1 rounded-full">
            View details
          </span>
        </div>
      </div>
    </div>
  )
}
