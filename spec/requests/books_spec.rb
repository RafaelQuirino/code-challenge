require "rails_helper"

RSpec.describe "POST /books/:id/reserve", type: :request do
  let!(:book) { Book.create!(name: "Clean Code", status: "available") }
  let!(:book_copy) { BookCopy.create!(book: book, status: "available") }
  let!(:user) { User.create!(email_address: "reader@example.com", password: "password123") }

  def reserve(book_id, email)
    post reserve_book_path(book_id), params: { email: email }
  end

  context "when book and user exist and a copy is available" do
    it "returns 201 and creates a reservation" do
      expect { reserve(book.id, user.email_address) }
        .to change(Reservation, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(JSON.parse(response.body)).to include("reservation_id")
    end

    it "marks the book copy as reserved" do
      reserve(book.id, user.email_address)
      expect(book_copy.reload.status).to eq("reserved")
    end
  end

  context "when no copies are available" do
    before { book_copy.update!(status: "reserved") }

    it "returns 422 and does not create a reservation" do
      expect { reserve(book.id, user.email_address) }
        .not_to change(Reservation, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["error"]).to eq("No available copies")
    end
  end

  context "when the user email is not found" do
    it "returns 404" do
      reserve(book.id, "nobody@example.com")
      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)["error"]).to eq("User not found")
    end
  end

  context "when the book does not exist" do
    it "returns 404" do
      reserve(0, user.email_address)
      expect(response).to have_http_status(:not_found)
    end
  end
end
