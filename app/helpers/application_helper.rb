module ApplicationHelper
  # telas onde aparece o chat do canto (controller => ações)
  TELAS_COM_CHAT = { "pets" => %w[index show], "favorites" => %w[index], "matches" => %w[index] }.freeze

  # o chat é só para quem adota: na lista de pets, na página do pet, nos favoritos e em "Minhas solicitações"
  def mostrar_chat?
    user_signed_in? && current_user.adota? && TELAS_COM_CHAT.fetch(controller_name, []).include?(action_name)
  end

  # cachorro ou gato no chat, conforme o que a pessoa escolheu no seletor da home (guardado no cookie "bicho")
  def bicho_do_chat
    cookies[:bicho] == "gato" ? "gato" : "cachorro"
  end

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
end
