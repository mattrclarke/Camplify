require "rails_helper"

RSpec.describe Message, type: :model do
  subject { build(:message) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:rv_listing) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:content) }

    it "is valid with valid attributes" do
      expect(subject).to be_valid
    end

    it "is invalid without content" do
      subject.content = nil
      expect(subject).not_to be_valid
    end
  end
end
