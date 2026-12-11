class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise \
    :database_authenticatable,
    :registerable,
    :recoverable,
    :rememberable,
    :validatable

  has_many :owned_lists,
    class_name: "List",
    foreign_key: :owner_id,
    inverse_of: :owner,
    dependent: :destroy
end
