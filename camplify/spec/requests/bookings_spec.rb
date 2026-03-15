require "rails_helper"

RSpec.describe "Bookings", type: :request do
  let(:owner) { create(:user) }
  let(:hirer) { create(:user) }
  let(:listing) { create(:rv_listing, user: owner) }

  describe "POST /listings/:listing_id/bookings" do
    let(:valid_params) do
      { start_date: 1.week.from_now.to_date, end_date: 2.weeks.from_now.to_date }
    end

    context "as a hirer (not the owner)" do
      it "creates a pending booking" do
        post "/listings/#{listing.id}/bookings",
             params: valid_params,
             headers: auth_headers(hirer)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["status"]).to eq("pending")
        expect(json["user_id"]).to eq(hirer.id)
        expect(json["rv_listing_id"]).to eq(listing.id)
        expect(json["listing"]["title"]).to eq(listing.title)
      end
    end

    context "as the listing owner" do
      it "returns 403" do
        post "/listings/#{listing.id}/bookings",
             params: valid_params,
             headers: auth_headers(owner)

        expect(response).to have_http_status(:forbidden)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Cannot book your own listing")
      end
    end

    context "with invalid dates" do
      it "returns 422 when end_date is before start_date" do
        post "/listings/#{listing.id}/bookings",
             params: { start_date: 2.weeks.from_now.to_date, end_date: 1.week.from_now.to_date },
             headers: auth_headers(hirer)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("End date must be after start date")
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/listings/#{listing.id}/bookings", params: valid_params

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with a non-existent listing" do
      it "returns 404" do
        post "/listings/99999/bookings",
             params: valid_params,
             headers: auth_headers(hirer)

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /bookings" do
    let!(:hirer_booking) do
      create(:booking, user: hirer, rv_listing: listing)
    end

    let(:other_owner) { create(:user) }
    let(:other_listing) { create(:rv_listing, user: other_owner) }
    let!(:other_booking) do
      create(:booking, user: create(:user), rv_listing: other_listing)
    end

    context "as a hirer" do
      it "returns bookings where the user is the hirer" do
        get "/bookings", headers: auth_headers(hirer)

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json.length).to eq(1)
        expect(json.first["user_id"]).to eq(hirer.id)
      end
    end

    context "as a listing owner" do
      it "returns bookings on the owner's listings" do
        get "/bookings", headers: auth_headers(owner)

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json.length).to eq(1)
        expect(json.first["rv_listing_id"]).to eq(listing.id)
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        get "/bookings"

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH /bookings/:id/confirm" do
    let!(:booking) { create(:booking, user: hirer, rv_listing: listing) }

    context "as the listing owner" do
      it "confirms the booking" do
        patch "/bookings/#{booking.id}/confirm", headers: auth_headers(owner)

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["status"]).to eq("confirmed")
      end
    end

    context "as the hirer (not the listing owner)" do
      it "returns 403" do
        patch "/bookings/#{booking.id}/confirm", headers: auth_headers(hirer)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "as an unrelated user" do
      it "returns 403" do
        other = create(:user)
        patch "/bookings/#{booking.id}/confirm", headers: auth_headers(other)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        patch "/bookings/#{booking.id}/confirm"

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH /bookings/:id/reject" do
    let!(:booking) { create(:booking, user: hirer, rv_listing: listing) }

    context "as the listing owner" do
      it "rejects the booking" do
        patch "/bookings/#{booking.id}/reject", headers: auth_headers(owner)

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["status"]).to eq("rejected")
      end
    end

    context "as the hirer (not the listing owner)" do
      it "returns 403" do
        patch "/bookings/#{booking.id}/reject", headers: auth_headers(hirer)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        patch "/bookings/#{booking.id}/reject"

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
