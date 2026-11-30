class CheckoutsController < ApplicationController
  before_action :debug_customer_session
  before_action :authenticate_customer!
  before_action :load_cart

  def show
    @customer = current_customer
    @provinces = Province.order(:name)
  end

  def create
    @customer = current_customer
    @provinces = Province.order(:name)
    @customer.assign_attributes(address_params)

    if @customer.street_address.blank? ||
       @customer.city.blank? ||
       @customer.postal_code.blank? ||
       @customer.province.nil?

      flash.now[:alert] = "Please complete your shipping address."
      return render :show, status: :unprocessable_entity
    end

    Order.transaction do
      @subtotal = 0

      @cart_items = Product.where(id: session[:cart].keys)
                           .order(:id).lock.to_a

      if @cart_items.size != session[:cart].size
        raise "A product in your bag is no longer available."
      end

      @cart_items.each do |product|
        quantity = session[:cart][product.id.to_s].to_i

        if quantity <= 0 || quantity > product.stock_quantity
          raise "Insufficient stock for #{product.name}."
        end

        @subtotal += product.price * quantity
      end

      province = @customer.province

      gst = (@subtotal * province.gst_rate / 100).round(2)
      pst = (@subtotal * province.pst_rate / 100).round(2)
      hst = (@subtotal * province.hst_rate / 100).round(2)

      @customer.save!

      @order = @customer.orders.create!(
        street_address: @customer.street_address,
        city: @customer.city,
        postal_code: @customer.postal_code,
        province_name: province.name,
        subtotal: @subtotal,
        gst: gst,
        pst: pst,
        hst: hst,
        grand_total: @subtotal + gst + pst + hst,
        status: "unpaid"
      )

      @cart_items.each do |product|
        quantity = session[:cart][product.id.to_s].to_i

        @order.order_items.create!(
          product: product,
          product_name: product.name,
          quantity: quantity,
          unit_price: product.price,
          line_total: product.price * quantity
        )

        product.update!(
          stock_quantity: product.stock_quantity - quantity
        )
      end
    end

    session[:cart] = {}

    redirect_to order_path(@order),
                notice: "Your order has been placed successfully!",
                status: :see_other

  rescue ActiveRecord::RecordInvalid, RuntimeError => e
    flash.now[:alert] = e.message
    render :show, status: :unprocessable_entity
  end

  private

  def debug_customer_session
    value = session["warden.user.customer.key"]

    Rails.logger.info "CUSTOMER SESSION TYPE: #{value.class}"

    if value.is_a?(Hash)
      Rails.logger.info "CUSTOMER SESSION KEY TYPES: #{value.keys.map(&:class).inspect}"
      Rails.logger.info "CUSTOMER SESSION VALUE TYPES: #{value.values.map(&:class).inspect}"
      Rails.logger.info "CUSTOMER SESSION KNOWN KEYS: #{value.keys.select { |k| %w[id username email created_at updated_at _aj_serialized _aj_symbol_keys].include?(k.to_s) }.inspect}"
    end
  end

  def load_cart
    session[:cart] ||= {}

    @cart_items = Product.where(id: session[:cart].keys)

    if @cart_items.empty?
      redirect_to cart_path, alert: "Your shopping bag is empty."
      return
    end

    @subtotal = @cart_items.sum do |product|
      product.price * session[:cart][product.id.to_s].to_i
    end
  end

  def address_params
    params.require(:customer).permit(
      :street_address,
      :city,
      :postal_code,
      :province_id
    )
  end
end