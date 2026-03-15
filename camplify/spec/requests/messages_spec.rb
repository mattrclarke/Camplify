require "rails_helper"

RSpec.describe "Messages", type: :request do
  let(:owner) { create(:user) }
  let(:hirer) { create(:user) }
  let(:listing) { create(:rv_listing, user: owner) }

  describe "POST /listings/:listing_id/messages" do
    context "when authenticated" do
      it "creates a message on the listing" do
        post "/listings/#{listing.id}/messages",
             params: { content: "Is this RV available next week?" },
             headers: auth_headers(hirer)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["content"]).to eq("Is this RV available next week?")
        expect(json["user_id"]).to eq(hirer.id)
        expect(json["rv_listing_id"]).to eq(listing.id)
        expect(json["sender_name"]).to eq(hirer.name)
      end

      it "returns 422 with blank content" do
        post "/listings/#{listing.id}/messages",
             params: { content: "" },
             headers: auth_headers(hirer)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Content can't be blank")
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/listings/#{listing.id}/messages",
             params: { content: "Hello" }

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with a non-existent listing" do
      it "returns 404" do
        post "/listings/99999/messages",
             params: { content: "Hello" },
             headers: auth_headers(hirer)

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /listings/:listing_id/messages" do
    before do
      create(:message, user: hirer, rv_listing: listing, content: "First message")
      create(:message, user: owner, rv_listing: listing, content: "Reply from owner")
    end

    context "when authenticated" do
      it "returns all messages for the listing with sender names" do
        get "/listings/#{listing.id}/messages", headers: auth_headers(hirer)

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json.length).to eq(2)
        expect(json.first["sender_name"]).to be_present
        expect(json.first["content"]).to eq("First message")
      end
    end

    context "when unauthenticated" do
      it "returns 401" do
        get "/listings/#{listing.id}/messages"

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
