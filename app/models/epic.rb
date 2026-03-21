class Epic < ApplicationRecord
  belongs_to :project
  has_many :tasks, dependent: :destroy

  validates :title, :status, presence: true
end
