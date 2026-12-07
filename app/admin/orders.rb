ActiveAdmin.register Order do
  permit_params :status

  menu label: "Customer Orders"

  actions :index, :show, :edit, :update

  config.filters = false

  index do
    column :id

    column "Customer" do |order|
      order.customer.username
    end

    column :province_name

    column "Total" do |order|
      number_to_currency(order.grand_total)
    end

    column :status
    column :created_at

    actions
  end

  show do
    attributes_table do
      row :id

      row "Customer" do |order|
        order.customer.username
      end

      row :street_address
      row :city
      row :province_name
      row :postal_code
      row :subtotal
      row :gst
      row :pst
      row :hst
      row :grand_total
      row :status
      row :created_at
    end

    panel "Purchased Products" do
      table_for order.order_items do
        column :product_name
        column :quantity

        column :unit_price do |item|
          number_to_currency(item.unit_price)
        end

        column :line_total do |item|
          number_to_currency(item.line_total)
        end
      end
    end
  end

  form do |f|
    f.semantic_errors

    f.inputs "Order Status" do
      f.input :status,
              as: :select,
              collection: %w[unpaid paid shipped],
              include_blank: false
    end

    f.actions
  end
end
