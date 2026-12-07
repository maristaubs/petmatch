Geocoder.configure(
  # usa o OpenStreetMap (Nominatim), que é gratuito e não precisa de chave
  lookup: :nominatim,
  # o OpenStreetMap recusa pedidos sem identificação
  http_headers: { "User-Agent" => "PetMatch (projeto Le Wagon)" },
  timeout: 5,
  units: :km
)
