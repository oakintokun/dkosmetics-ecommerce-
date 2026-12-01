provinces = [
  ["Alberta", "AB", 5, 0, 0],
  ["British Columbia", "BC", 5, 7, 0],
  ["Manitoba", "MB", 5, 7, 0],
  ["New Brunswick", "NB", 0, 0, 15],
  ["Newfoundland and Labrador", "NL", 0, 0, 15],
  ["Nova Scotia", "NS", 0, 0, 14],
  ["Ontario", "ON", 0, 0, 13],
  ["Prince Edward Island", "PE", 0, 0, 15],
  ["Quebec", "QC", 5, 9.975, 0],
  ["Saskatchewan", "SK", 5, 6, 0],
  ["Northwest Territories", "NT", 5, 0, 0],
  ["Nunavut", "NU", 5, 0, 0],
  ["Yukon", "YT", 5, 0, 0]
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