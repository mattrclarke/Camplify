require "rails_helper"

RSpec.describe JsonWebToken do
  let(:user) { create(:user) }
  let(:payload) { { user_id: user.id } }

  describe ".encode" do
    it "returns a JWT string" do
      token = described_class.encode(payload)
      expect(token).to be_a(String)
      expect(token.split(".").length).to eq(3)
    end

    it "includes the payload data" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)
      expect(decoded[:user_id]).to eq(user.id)
    end

    it "sets an expiration" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)
      expect(decoded[:exp]).to be_present
    end
  end

  describe ".decode" do
    it "decodes a valid token" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)

      expect(decoded).to be_a(HashWithIndifferentAccess)
      expect(decoded[:user_id]).to eq(user.id)
    end

    it "returns nil for an expired token" do
      token = described_class.encode(payload, 1.hour.ago)
      expect(described_class.decode(token)).to be_nil
    end

    it "returns nil for an invalid token" do
      expect(described_class.decode("garbage.token.here")).to be_nil
    end

    it "returns nil for a nil token" do
      expect(described_class.decode(nil)).to be_nil
    end
  end
end
