provinces = [
  [ "Alberta", "AB", 5, 0, 0 ],
  [ "British Columbia", "BC", 5, 7, 0 ],
  [ "Manitoba", "MB", 5, 7, 0 ],
  [ "New Brunswick", "NB", 0, 0, 15 ],
  [ "Newfoundland and Labrador", "NL", 0, 0, 15 ],
  [ "Nova Scotia", "NS", 0, 0, 14 ],
  [ "Ontario", "ON", 0, 0, 13 ],
  [ "Prince Edward Island", "PE", 0, 0, 15 ],
  [ "Quebec", "QC", 5, 9.975, 0 ],
  [ "Saskatchewan", "SK", 5, 6, 0 ],
  [ "Northwest Territories", "NT", 5, 0, 0 ],
  [ "Nunavut", "NU", 5, 0, 0 ],
  [ "Yukon", "YT", 5, 0, 0 ]
]

provinces.each do |name, code, gst, pst, hst|
  province = Province.find_or_initialize_by(code: code)

  province.update!(
    name: name,
    gst_rate: gst,
    pst_rate: pst,
    hst_rate: hst
  )
end

puts "#{Province.count} provinces and territories available."

# DKOSMETICS product catalogue
require "json"

catalogue = JSON.parse(
  File.read(Rails.root.join("db/catalogue.json"))
)

catalogue.each do |item|
  category = Category.find_or_create_by!(
    name: item["category"]
  ) do |record|
    record.description = item["category_description"]
  end

  product = Product.find_or_initialize_by(
    name: item["name"]
  )

  if product.new_record?
    product.assign_attributes(
      description: item["description"],
      price: item["price"],
      sale_price: item["sale_price"],
      stock_quantity: item["stock_quantity"],
      category: category
    )

    product.save!
  end

  image_path = Rails.root.join(
    "db/product_images", item["image"]
  )

  if File.exist?(image_path) && !product.image.attached?
    File.open(image_path, "rb") do |file|
      product.image.attach(
        io: file,
        filename: item["image"],
        content_type: "image/jpeg"
      )
    end
  end
end

puts "#{Product.count} products available."
puts "#{Product.all.count { |p| p.image.attached? }} products with images."

# Product tags and many-to-many relationships
[ "Everyday Beauty", "Glam Collection", "Evening Look",
 "Beauty Essentials", "Limited Edition" ].each do |name|
  Tag.find_or_create_by!(name: name)
end

{
  "Clear Shine Gloss" => [ "Everyday Beauty", "Beauty Essentials" ],
  "Rose Glow Gloss" => [ "Everyday Beauty", "Glam Collection" ]
}.each do |product_name, tag_names|
  product = Product.find_by(name: product_name)
  next unless product

  Tag.where(name: tag_names).each do |tag|
    ProductTag.find_or_create_by!(product: product, tag: tag)
  end
end

puts "#{Tag.count} product tags available."
