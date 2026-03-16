const API = 'http://localhost:3000'

export async function getListings() {
  const res = await fetch(`${API}/listings`)
  if (!res.ok) throw new Error('Failed to fetch listings')
  return res.json()
}

export async function login(email, password) {
  const res = await fetch(`${API}/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password }),
  })
  const data = await res.json()
  if (!res.ok) throw new Error(data.errors?.join(', ') || 'Login failed')
  return data
}

export async function signup(name, email, password) {
  const res = await fetch(`${API}/signup`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name, email, password, password_confirmation: password }),
  })
  const data = await res.json()
  if (!res.ok) throw new Error(data.errors?.join(', ') || 'Signup failed')
  return data
}

export async function createListing(token, { title, description, location, price_per_day }) {
  const res = await fetch(`${API}/listings`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ title, description, location, price_per_day }),
  })
  const data = await res.json()
  if (!res.ok) throw new Error(data.errors?.join(', ') || 'Failed to create listing')
  return data
}

export async function getBookings(token) {
  const res = await fetch(`${API}/bookings`, {
    headers: { Authorization: `Bearer ${token}` },
  })
  if (!res.ok) throw new Error('Failed to fetch bookings')
  return res.json()
}

export async function createBooking(token, listingId, startDate, endDate) {
  const res = await fetch(`${API}/listings/${listingId}/bookings`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ start_date: startDate, end_date: endDate }),
  })
  const data = await res.json()
  if (!res.ok) throw new Error(data.errors?.join(', ') || 'Booking failed')
  return data
}

export async function confirmBooking(token, bookingId) {
  const res = await fetch(`${API}/bookings/${bookingId}/confirm`, {
    method: 'PATCH',
    headers: { Authorization: `Bearer ${token}` },
  })
  if (!res.ok) throw new Error('Failed to confirm booking')
  return res.json()
}

export async function rejectBooking(token, bookingId) {
  const res = await fetch(`${API}/bookings/${bookingId}/reject`, {
    method: 'PATCH',
    headers: { Authorization: `Bearer ${token}` },
  })
  if (!res.ok) throw new Error('Failed to reject booking')
  return res.json()
}

export async function getMessages(token, listingId) {
  const res = await fetch(`${API}/listings/${listingId}/messages`, {
    headers: { Authorization: `Bearer ${token}` },
  })
  if (!res.ok) throw new Error('Failed to fetch messages')
  return res.json()
}

export async function sendMessage(token, listingId, content) {
  const res = await fetch(`${API}/listings/${listingId}/messages`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ content }),
  })
  const data = await res.json()
  if (!res.ok) throw new Error(data.errors?.join(', ') || 'Failed to send message')
  return data
}
