class Project < ApplicationRecord
  has_many :epics, dependent: :destroy

  validates :name, presence: true
end
