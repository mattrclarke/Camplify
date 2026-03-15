import { useState, useEffect, useCallback } from 'react'
import Navbar from './components/Navbar'
import Hero from './components/Hero'
import ListingsView from './components/ListingsView'
import BookingsView from './components/BookingsView'
import DetailModal from './components/DetailModal'
import AuthModal from './components/AuthModal'
import ListRVModal from './components/ListRVModal'
import { getListings } from './api'

export default function App() {
  const [token, setToken] = useState(() => localStorage.getItem('rv_token'))
  const [currentUser, setCurrentUser] = useState(() => {
    const stored = localStorage.getItem('rv_user')
    return stored ? JSON.parse(stored) : null
  })

  const [view, setView] = useState('listings')
  const [modal, setModal] = useState(null)
  const [selectedListing, setSelectedListing] = useState(null)

  const [listings, setListings] = useState([])
  const [listingsStatus, setListingsStatus] = useState('loading')

  const fetchListings = useCallback(async () => {
    setListingsStatus('loading')
    try {
      const data = await getListings()
      setListings(data)
      setListingsStatus(data.length === 0 ? 'empty' : 'success')
    } catch {
      setListingsStatus('error')
    }
  }, [])

  useEffect(() => {
    fetchListings()
  }, [fetchListings])

  function handleAuthSuccess(data) {
    setToken(data.token)
    setCurrentUser(data.user)
    localStorage.setItem('rv_token', data.token)
    localStorage.setItem('rv_user', JSON.stringify(data.user))
    setModal(null)
  }

  function logout() {
    setToken(null)
    setCurrentUser(null)
    localStorage.removeItem('rv_token')
    localStorage.removeItem('rv_user')
    setView('listings')
  }

  function openDetail(listing) {
    setSelectedListing(listing)
    setModal('detail')
  }

  function closeModal() {
    setModal(null)
    setSelectedListing(null)
  }

  function showBookingsView() {
    if (!token) {
      setModal('login')
      return
    }
    setView('bookings')
  }

  function showListModal() {
    if (!token) {
      setModal('login')
      return
    }
    setModal('listRV')
  }

  return (
    <div className="bg-gray-50 min-h-screen">
      <Navbar
        currentUser={currentUser}
        onLogin={() => setModal('login')}
        onSignup={() => setModal('signup')}
        onLogout={logout}
        onMyBookings={showBookingsView}
        onListRV={showListModal}
        onLogoClick={() => setView('listings')}
      />
      <Hero />

      {view === 'listings' ? (
        <ListingsView
          listings={listings}
          status={listingsStatus}
          onRetry={fetchListings}
          onCardClick={openDetail}
        />
      ) : (
        <BookingsView
          token={token}
          currentUser={currentUser}
          onBack={() => setView('listings')}
        />
      )}

      {modal === 'detail' && selectedListing && (
        <DetailModal
          listing={selectedListing}
          token={token}
          currentUser={currentUser}
          onClose={closeModal}
          onLoginRequired={() => {
            closeModal()
            setModal('login')
          }}
        />
      )}

      {(modal === 'login' || modal === 'signup') && (
        <AuthModal
          type={modal}
          onClose={closeModal}
          onSuccess={handleAuthSuccess}
          onSwitch={(t) => setModal(t)}
        />
      )}

      {modal === 'listRV' && (
        <ListRVModal
          token={token}
          onClose={closeModal}
          onSuccess={() => {
            closeModal()
            fetchListings()
          }}
        />
      )}
    </div>
  )
}
