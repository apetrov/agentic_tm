class Comment < ApplicationRecord
  belongs_to :task

  validates :author, :body, presence: true
end
