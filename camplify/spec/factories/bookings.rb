FactoryBot.define do
  factory :booking do
    start_date { 1.week.from_now.to_date }
    end_date { 2.weeks.from_now.to_date }
    status { "pending" }
    association :user
    association :rv_listing

    trait :confirmed do
      status { "confirmed" }
    end

    trait :rejected do
      status { "rejected" }
    end
  end
end
