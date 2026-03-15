puts "Seeding database..."

owner = User.find_or_create_by!(email: "owner@example.com") do |u|
  u.name = "Sarah Mitchell"
  u.password = "password123"
  u.password_confirmation = "password123"
end

hirer = User.find_or_create_by!(email: "hirer@example.com") do |u|
  u.name = "James Cooper"
  u.password = "password123"
  u.password_confirmation = "password123"
end

listings_data = [
  { title: "Luxury Motorhome", description: "A spacious and modern motorhome perfect for family road trips. Features a full kitchen, bathroom, and sleeps up to 6. Air conditioning and solar panels included.", location: "Sydney, NSW", price_per_day: 250.00 },
  { title: "Compact Campervan", description: "Ideal for couples looking to explore the coast. Easy to drive and park, with a pop-top roof for extra headroom. Includes a small kitchen and comfortable double bed.", location: "Melbourne, VIC", price_per_day: 120.00 },
  { title: "Off-Road Caravan", description: "Built tough for the Australian outback. Independent suspension, water tanks, and solar power let you go completely off-grid. Sleeps 4 with a rear bunk setup.", location: "Brisbane, QLD", price_per_day: 180.00 },
  { title: "Vintage VW Kombi", description: "A lovingly restored 1972 Kombi van. Perfect for festivals, beach trips, and Instagram. Sleeps 2 with a retro interior you'll never forget.", location: "Byron Bay, NSW", price_per_day: 95.00 },
  { title: "Family Caravan with Bunks", description: "A modern caravan with triple bunks for the kids and a queen bed for the parents. Fully self-contained with ensuite, TV, and outdoor awning.", location: "Gold Coast, QLD", price_per_day: 160.00 },
  { title: "4WD Camper Trailer", description: "Lightweight and rugged pop-up camper trailer. Tow it behind your 4WD and camp anywhere. Includes annex, kitchen slide, and rooftop tent.", location: "Adelaide, SA", price_per_day: 85.00 }
]

listings_data.each do |data|
  RvListing.find_or_create_by!(title: data[:title], user: owner) do |l|
    l.description = data[:description]
    l.location = data[:location]
    l.price_per_day = data[:price_per_day]
  end
end

puts "Created #{User.count} users and #{RvListing.count} listings."
