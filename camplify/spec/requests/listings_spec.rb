require "rails_helper"

RSpec.describe "Listings", type: :request do
  let(:owner) { create(:user) }
  let(:other_user) { create(:user) }

  describe "GET /listings" do
    it "returns all listings without authentication" do
      create_list(:rv_listing, 3, user: owner)

      get "/listings"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(3)
    end

    it "returns an empty array when no listings exist" do
      get "/listings"

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq([])
    end
  end

  describe "GET /listings/:id" do
    let!(:listing) { create(:rv_listing, user: owner) }

    it "returns a single listing without authentication" do
      get "/listings/#{listing.id}"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["title"]).to eq(listing.title)
      expect(json["price_per_day"]).to eq(listing.price_per_day.to_s)
    end

    it "returns 404 for a non-existent listing" do
      get "/listings/99999"

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["errors"]).to include("Listing not found")
    end
  end

  describe "POST /listings" do
    let(:valid_params) do
      {
        title: "Luxury RV",
        description: "A beautiful motorhome",
        location: "Sydney",
        price_per_day: 150.00
      }
    end

    context "when authenticated" do
      it "creates a listing owned by the current user" do
        post "/listings", params: valid_params, headers: auth_headers(owner)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["title"]).to eq("Luxury RV")
        expect(json["user_id"]).to eq(owner.id)
      end

      it "returns 422 with invalid params" do
        post "/listings", params: { title: "" }, headers: auth_headers(owner)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to be_present
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/listings", params: valid_params

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH /listings/:id" do
    let!(:listing) { create(:rv_listing, user: owner) }

    context "as the owner" do
      it "updates the listing" do
        patch "/listings/#{listing.id}",
              params: { title: "Updated Title" },
              headers: auth_headers(owner)

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["title"]).to eq("Updated Title")
      end

      it "returns 422 with invalid params" do
        patch "/listings/#{listing.id}",
              params: { price_per_day: -5 },
              headers: auth_headers(owner)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "as a non-owner" do
      it "returns 403" do
        patch "/listings/#{listing.id}",
              params: { title: "Hacked" },
              headers: auth_headers(other_user)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        patch "/listings/#{listing.id}", params: { title: "Hacked" }

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "DELETE /listings/:id" do
    let!(:listing) { create(:rv_listing, user: owner) }

    context "as the owner" do
      it "deletes the listing and returns 204" do
        expect {
          delete "/listings/#{listing.id}", headers: auth_headers(owner)
        }.to change(RvListing, :count).by(-1)

        expect(response).to have_http_status(:no_content)
      end
    end

    context "as a non-owner" do
      it "returns 403" do
        delete "/listings/#{listing.id}", headers: auth_headers(other_user)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        delete "/listings/#{listing.id}"

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
