ActiveAdmin.register Province do
  permit_params :name, :code, :gst_rate, :pst_rate, :hst_rate

  menu label: "Provinces & Taxes"

  actions :index, :show, :edit, :update

  config.filters = false

  index do
    column :name
    column :code

    column "GST (%)" do |province|
      province.gst_rate
    end

    column "PST / QST (%)" do |province|
      province.pst_rate
    end

    column "HST (%)" do |province|
      province.hst_rate
    end

    actions
  end

  form do |f|
    f.semantic_errors

    f.inputs "Provincial Tax Information" do
      f.input :name
      f.input :code
      f.input :gst_rate, input_html: { step: 0.001 }
      f.input :pst_rate, input_html: { step: 0.001 }
      f.input :hst_rate, input_html: { step: 0.001 }
    end

    f.actions
  end
end
