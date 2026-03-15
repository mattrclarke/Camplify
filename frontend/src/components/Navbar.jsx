export default function Navbar({
  currentUser,
  onLogin,
  onSignup,
  onLogout,
  onMyBookings,
  onListRV,
  onLogoClick,
}) {
  return (
    <nav className="bg-white border-b border-gray-200 sticky top-0 z-50">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex justify-between items-center h-16">
          <button
            onClick={onLogoClick}
            className="flex items-center gap-2 hover:opacity-80 transition"
          >
            <svg className="w-8 h-8 text-brand-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M8 7h8m-8 4h4m-2 4h6M5 20h14a2 2 0 002-2V6a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"
              />
            </svg>
            <span className="text-xl font-bold text-gray-900">RV Marketplace</span>
          </button>

          <div className="flex items-center gap-3">
            {currentUser ? (
              <>
                <span className="text-sm text-gray-600">
                  Hi, <strong>{currentUser.name}</strong>
                </span>
                <button
                  onClick={onMyBookings}
                  className="text-sm font-medium text-gray-600 hover:text-gray-900 transition"
                >
                  My Bookings
                </button>
                <button
                  onClick={onListRV}
                  className="text-sm font-medium text-brand-600 hover:text-brand-700 transition"
                >
                  List your RV
                </button>
                <button
                  onClick={onLogout}
                  className="text-sm font-medium text-gray-500 hover:text-gray-900 transition"
                >
                  Log out
                </button>
              </>
            ) : (
              <>
                <button
                  onClick={onLogin}
                  className="text-sm font-medium text-gray-600 hover:text-gray-900 transition"
                >
                  Log in
                </button>
                <button
                  onClick={onSignup}
                  className="text-sm font-medium bg-brand-600 text-white px-4 py-2 rounded-lg hover:bg-brand-700 transition"
                >
                  Sign up
                </button>
              </>
            )}
          </div>
        </div>
      </div>
    </nav>
  )
}
