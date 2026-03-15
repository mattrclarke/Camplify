require "rails_helper"

RSpec.describe "Authentication", type: :request do
  describe "POST /signup" do
    let(:valid_params) do
      {
        name: "Jane Doe",
        email: "jane@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    end

    context "with valid params" do
      it "creates a user and returns a token" do
        post "/signup", params: valid_params

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["token"]).to be_present
        expect(json["user"]["email"]).to eq("jane@example.com")
        expect(json["user"]["name"]).to eq("Jane Doe")
        expect(json["user"]).not_to have_key("password_digest")
      end

      it "creates a new User record" do
        expect { post "/signup", params: valid_params }.to change(User, :count).by(1)
      end
    end

    context "with missing fields" do
      it "returns 422 with errors" do
        post "/signup", params: { name: "", email: "", password: "" }

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to be_present
      end
    end

    context "with duplicate email" do
      before { create(:user, email: "jane@example.com") }

      it "returns 422 with uniqueness error" do
        post "/signup", params: valid_params

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Email has already been taken")
      end
    end

    context "with mismatched password confirmation" do
      it "returns 422" do
        post "/signup", params: valid_params.merge(password_confirmation: "wrong")

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Password confirmation doesn't match Password")
      end
    end
  end

  describe "POST /login" do
    let!(:user) { create(:user, email: "jane@example.com", password: "password123") }

    context "with valid credentials" do
      it "returns a token and user data" do
        post "/login", params: { email: "jane@example.com", password: "password123" }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["token"]).to be_present
        expect(json["user"]["email"]).to eq("jane@example.com")
      end
    end

    context "with wrong password" do
      it "returns 401" do
        post "/login", params: { email: "jane@example.com", password: "wrongpass" }

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Invalid email or password")
      end
    end

    context "with non-existent email" do
      it "returns 401" do
        post "/login", params: { email: "nobody@example.com", password: "password123" }

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Invalid email or password")
      end
    end

    context "with case-insensitive email" do
      it "authenticates successfully" do
        post "/login", params: { email: "JANE@EXAMPLE.COM", password: "password123" }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["token"]).to be_present
      end
    end
  end

  describe "Authorization" do
    context "without a token" do
      it "returns 401 on protected endpoints" do
        get "/bookings"

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Unauthorized")
      end
    end

    context "with an invalid token" do
      it "returns 401" do
        get "/bookings", headers: { "Authorization" => "Bearer invalid.token.here" }

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with an expired token" do
      it "returns 401" do
        user = create(:user)
        token = JsonWebToken.encode({ user_id: user.id }, 1.hour.ago)
        get "/bookings", headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
