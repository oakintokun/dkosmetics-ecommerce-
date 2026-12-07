require "stripe"

class PaymentsController < ApplicationController
  before_action :authenticate_customer!
  before_action :set_order
  before_action :configure_stripe

  def create
    unless @order.status == "unpaid"
      return redirect_to order_path(@order),
                         alert: "This order has already been processed."
    end

    checkout_session = nil
    already_paid = false

    @order.with_lock do
      if @order.status != "unpaid"
        already_paid = true
      else
        if @order.stripe_checkout_session_id.present?
          checkout_session = Stripe::Checkout::Session.retrieve(
            @order.stripe_checkout_session_id
          )

          if verified_payment?(checkout_session)
            @order.update!(status: "paid")
            already_paid = true
          end
        end

        if !already_paid &&
           (checkout_session.nil? || checkout_session.status == "expired")

          checkout_session = Stripe::Checkout::Session.create(
            {
              allowed_payment_method_types: [ "card" ],
              mode: "payment",

              line_items: [
                {
                  price_data: {
                    currency: "cad",
                    product_data: {
                      name: "Dkosmetics Order ##{@order.id}"
                    },
                    unit_amount: (@order.grand_total * 100).round.to_i
                  },
                  quantity: 1
                }
              ],

              customer_email: current_customer.email,

              client_reference_id: @order.id.to_s,

              metadata: {
                order_id: @order.id.to_s,
                customer_id: current_customer.id.to_s
              },

              success_url: payment_success_order_url(@order) +
                "?session_id={CHECKOUT_SESSION_ID}",

              cancel_url: payment_cancel_order_url(@order)
            },
            {
              idempotency_key: "checkout-v2-order-#{@order.id}-#{@order.stripe_checkout_session_id || 'initial'}"
            }
          )

          @order.update!(
            stripe_checkout_session_id: checkout_session.id
          )
        end
      end
    end

    if already_paid
      redirect_to order_path(@order),
                  notice: "Your order has already been paid."
    elsif checkout_session.status == "open"
      redirect_to checkout_session.url,
                  allow_other_host: true,
                  status: :see_other
    else
      redirect_to order_path(@order),
                  alert: "Payment is awaiting confirmation."
    end

  rescue Stripe::StripeError => e
    Rails.logger.error("Stripe error: #{e.class} | Message: #{e.message}")

    redirect_to order_path(@order),
                alert: "Unable to start payment. Please try again."
  end

  def success
    unless params[:session_id].present? &&
           params[:session_id] == @order.stripe_checkout_session_id
      return redirect_to order_path(@order),
                         alert: "Invalid payment session."
    end

    checkout_session = Stripe::Checkout::Session.retrieve(
      params[:session_id]
    )

    if verified_payment?(checkout_session)
      @order.with_lock do
        @order.update!(status: "paid") if @order.status == "unpaid"
      end

      redirect_to order_path(@order),
                  notice: "Payment successful! Thank you for your purchase."
    else
      redirect_to order_path(@order),
                  alert: "Payment could not be verified."
    end

  rescue Stripe::StripeError => e
    Rails.logger.error("Stripe error: #{e.class} | Message: #{e.message}")

    redirect_to order_path(@order),
                alert: "Unable to verify your payment."
  end

  def cancel
    redirect_to order_path(@order),
                alert: "Payment cancelled. You can try again."
  end

  private

  def set_order
    @order = current_customer.orders.find(params[:id])
  end

  def configure_stripe
    Stripe.api_key = Rails.application.credentials.dig(
      :stripe, :secret_key
    )
  end

  def verified_payment?(checkout_session)
    checkout_session.id == @order.stripe_checkout_session_id &&
      checkout_session.payment_status == "paid" &&
      checkout_session.status == "complete" &&
      checkout_session.client_reference_id == @order.id.to_s &&
      checkout_session.metadata["order_id"] == @order.id.to_s &&
      checkout_session.metadata["customer_id"] == @order.customer_id.to_s &&
      checkout_session.currency == "cad" &&
      checkout_session.amount_total == (@order.grand_total * 100).round.to_i &&
      checkout_session.livemode == false
  end
end
