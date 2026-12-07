ActiveAdmin.register Tag do
  permit_params :name

  menu priority: 3, label: "Product Tags"

  config.filters = false

  index do
    selectable_column
    id_column
    column :name
    column("Products") { |tag| tag.products.count }
    actions
  end

  show do
    attributes_table do
      row :name
      row("Products") do |tag|
        tag.products.pluck(:name).join(", ")
      end
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.inputs "Tag Information" do
      f.input :name
    end

    f.actions
  end
end
