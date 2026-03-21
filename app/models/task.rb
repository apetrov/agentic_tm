class Task < ApplicationRecord
  belongs_to :epic
  has_many :comments, dependent: :destroy

  validates :title, :status, presence: true
end
