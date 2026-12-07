module Customers
  class SessionsController < Devise::SessionsController
    def new
      self.resource = resource_class.new
      render "customers/sessions/new"
    end

    def create
      username = params.dig(:customer, :username).to_s.strip.downcase
      password = params.dig(:customer, :password).to_s

      customer = Customer.find_by(username: username)

      if customer && customer.valid_password?(password) &&
         customer.active_for_authentication?

        sign_in(:customer, customer)
        redirect_to root_path,
                    notice: "Signed in successfully.",
                    status: :see_other
      else
        self.resource = Customer.new(username: username)
        flash.now[:alert] = "Invalid username or password."
        render "customers/sessions/new",
               status: :unprocessable_entity
      end
    end
  end
end
