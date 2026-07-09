require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
    let!(:expense1) { Expense.create!(description: "Lunch", amount: 100.00, category: food_category, date: Date.today, created_at: 2.days.ago) }
    let!(:expense2) { Expense.create!(description: "Taxi", amount: 50.00, category: transport_category, date: Date.today, created_at: 1.day.ago) }

    it "returns all expenses with category information" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end

    it "returns expenses in descending order by expense date, not creation time" do
      # expense1 was created most recently but its expense date is in the past,
      # so it must be ordered after the expense actually dated today.
      old_expense = Expense.create!(description: "Old rent", amount: 500.00, category: food_category, date: 10.days.ago.to_date, created_at: Time.current)

      get "/api/expenses"

      json = JSON.parse(response.body)
      today_expense_ids = [ expense1.id, expense2.id ]
      expect(json.first(2).map { |e| e["id"] }).to match_array(today_expense_ids)
      expect(json.last["id"]).to eq(old_expense.id)
    end

    context "when filtering by year and month" do
      it "filters by the expense date rather than the creation timestamp" do
        last_month_expense = Expense.create!(description: "Old bill", amount: 20.00, category: food_category, date: 1.month.ago.to_date, created_at: Time.current)

        get "/api/expenses", params: { year: Date.today.year, month: Date.today.month }

        json = JSON.parse(response.body)
        ids = json.map { |e| e["id"] }
        expect(ids).to include(expense1.id, expense2.id)
        expect(ids).not_to include(last_month_expense.id)
      end
    end
  end

  describe "POST /api/expenses" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          expense: {
            description: "Team Lunch",
            amount: 150.50,
            category_id: food_category.id,
            date: Date.today
          }
        }
      end

      it "creates a new expense" do
        expect {
          post "/api/expenses", params: valid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["description"]).to eq("Team Lunch")
        expect(json["amount"]).to eq("150.5")
      end
    end

    context "with invalid parameters" do
      it "with negative amounts" do
        invalid_params = {
          expense: {
            description: "Invalid expense",
            amount: -100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "with empty descriptions" do
        invalid_params = {
          expense: {
            description: "",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end
  end
end
