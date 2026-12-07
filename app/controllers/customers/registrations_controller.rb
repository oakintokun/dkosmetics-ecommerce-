module Customers
  class RegistrationsController < Devise::RegistrationsController
    def new
      build_resource
      set_minimum_password_length
      render "customers/registrations/new"
    end

    protected

    def after_sign_up_path_for(resource)
      root_path
    end
  end
end
