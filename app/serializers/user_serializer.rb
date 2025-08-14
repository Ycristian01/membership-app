class UserSerializer
  include JSONAPI::Serializer
  attributes :id, :email, :name, :created_at, :updated_at

  # TODO: admin functionality
  attribute :role do |user|
    user.respond_to?(:role) ? user.role : "user"
  end

  attribute :is_admin do |user|
    user.respond_to?(:admin?) ? user.admin? : false
  end
end
