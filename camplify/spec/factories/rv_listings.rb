FactoryBot.define do
  factory :rv_listing do
    title { Faker::Vehicle.make_and_model }
    description { Faker::Lorem.paragraph(sentence_count: 3) }
    location { Faker::Address.city }
    price_per_day { Faker::Commerce.price(range: 50.0..500.0) }
    association :user
  end
end
