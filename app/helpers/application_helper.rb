module ApplicationHelper
  # opções do Cloudinary para uma foto de pet no tamanho pedido.
  # se quem cadastrou enquadrou a foto (arrastar e zoom), corta primeiro esse pedaço
  def opcoes_da_foto(pet, photo, largura, altura)
    opcoes = { width: largura, height: altura, crop: :fill, gravity: :auto }
    recorte = pet.recortes[photo.key]
    return opcoes if recorte.blank?

    x, y, w, h = recorte.split(",").map(&:to_f)
    opcoes.merge(gravity: :center, transformation: [{ crop: :crop, x: x, y: y, width: w, height: h }])
  end

  def foto_do_pet(pet, photo, largura, altura, html = {})
    cl_image_tag photo.key, opcoes_da_foto(pet, photo, largura, altura).merge(html)
  end

  # classe do body conforme o perfil: quem cuida de pets tem as cores em bege.
  # no cadastro a pessoa ainda não tem conta: vale o que ela escolheu ("doar" ou "adotar")
  def classe_do_perfil
    perfil = user_signed_in? ? current_user.perfil : params[:quem]
    return "perfil-cuida" if %w[cuidar doar].include?(perfil)
    return "perfil-adota" if perfil == "adotar"
  end

  # distância entre dois endereços em texto: "3,3 km"; abaixo de 1 km, "menos de 1 km"
  def distancia(de, ate)
    km = de.distance_to(ate)
    return "menos de 1 km" if km < 1

    "#{number_with_precision(km, precision: 1, separator: ',')} km"
  end
end
