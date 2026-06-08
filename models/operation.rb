class Operation < Sequel::Model
  one_to_one :user
end
