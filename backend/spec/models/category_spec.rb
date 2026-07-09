require 'rails_helper'

RSpec.describe Category, type: :model do
  describe "validations" do
    it "is valid with a unique name" do
      expect(Category.new(name: "Groceries")).to be_valid
    end

    it "is invalid without a name" do
      category = Category.new(name: "")
      expect(category).not_to be_valid
      expect(category.errors[:name]).to include("can't be blank")
    end

    it "is invalid with a name longer than 100 characters" do
      category = Category.new(name: "a" * 101)
      expect(category).not_to be_valid
    end

    it "is invalid when a category with the same name already exists" do
      Category.create!(name: "Groceries")
      duplicate = Category.new(name: "Groceries")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to include("has already been taken")
    end

    it "treats names as case-insensitively unique" do
      Category.create!(name: "Groceries")
      duplicate = Category.new(name: "groceries")

      expect(duplicate).not_to be_valid
    end

    it "strips leading/trailing whitespace before validating" do
      category = Category.create!(name: "  Groceries  ")
      expect(category.name).to eq("Groceries")
    end
  end
end
