# frozen_string_literal: true

module RequestAuthentication
  def login_as_user(user)
    post "/api/v1/auth/login",
         params: {
           user: {
             email: user.email,
             password: "Test@123456"
           }
         },
         as: :json
  end
end

RSpec.configure do |config|
  config.include RequestAuthentication, type: :request
end
