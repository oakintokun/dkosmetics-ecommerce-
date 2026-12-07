class Customer < ApplicationRecord
  belongs_to :province, optional: true
has_many :orders, dependent: :restrict_with_error
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :validatable,
         authentication_keys: [ :username ],
         case_insensitive_keys: [ :username, :email ],
         strip_whitespace_keys: [ :username, :email ]

  validates :username,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { minimum: 3, maximum: 30 }

  before_validation :normalize_username

  private

  def normalize_username
    self.username = username.to_s.strip.downcase
  end
end
