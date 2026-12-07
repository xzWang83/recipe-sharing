class Comment < ApplicationRecord
  belongs_to :recipe
  belongs_to :user

  validates :body, presence: true, length: { maximum: 2000 }
end
