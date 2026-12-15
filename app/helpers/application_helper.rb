module ApplicationHelper
  # telas onde aparece o chat do canto (controller => ações)
  TELAS_COM_CHAT = {
    "pets" => %w[index show],
    "favorites" => %w[index],
    "matches" => %w[index show],
    "notifications" => %w[index],
    "configuracoes" => %w[show],
    "adoptions" => %w[edit]
  }.freeze

  # o chat é só para quem adota, nas telas da lista acima
  def mostrar_chat?
    user_signed_in? && current_user.adota? && TELAS_COM_CHAT.fetch(controller_name, []).include?(action_name)
  end

  # o favorito da pessoa logada para este pet (nil se ela não salvou), buscando todos de uma vez
  def favorito_de(pet)
    @favoritos ||= current_user.favorites.index_by(&:pet_id)
    @favoritos[pet.id]
  end

  # cachorro ou gato no chat, conforme o que a pessoa procura;
  # quem procura os dois (ou ainda não respondeu) vê um deles, sorteado a cada página
  def bicho_do_chat
    especies = current_user.casa&.especies || []
    especies.size == 1 ? especies.first : %w[cachorro gato].sample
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

  # classe do body de quem cuida de pets (cores em bege); quem adota fica com o amarelo do site.
  # no cadastro a pessoa ainda não tem conta: vale o que ela escolheu ("doar")
  def classe_do_perfil
    perfil = user_signed_in? ? current_user.perfil : params[:quem]
    "perfil-cuida" if %w[cuidar doar].include?(perfil)
  end

  # distância entre dois endereços em texto: "3,3 km"; abaixo de 1 km, "menos de 1 km"
  def distancia(de, ate)
    km = de.distance_to(ate)
    return "menos de 1 km" if km < 1

    "#{number_with_precision(km, precision: 1, separator: ',')} km"
  end
end
