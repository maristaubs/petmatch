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

  # a conversa que aparece ao abrir o chat: a última de hoje. Na página de um pet, só as conversas sobre ele;
  # nas outras telas, só as conversas sem pet (nil se não houver: o chat abre limpo, e as antigas ficam em "Anteriores")
  def conversa_do_chat
    pet = @pet || @match&.pet
    current_user.conversations.where.associated(:messages).distinct
                .where(pet: pet, updated_at: Time.current.all_day)
                .order(updated_at: :desc).first
  end

  # as perguntas prontas do chat, conforme a página em que a pessoa está
  def perguntas_do_chat
    case "#{controller_name}##{action_name}"
    when "pets#index"
      ["O que é a porcentagem de match?", "Como escolho o pet certo para mim?"]
    when "pets#show"
      ["#{@pet.artigo.capitalize} #{@pet.nome} combina comigo?", "Como peço para adotar?"]
    when "favorites#index"
      ["Qual dos meus favoritos combina mais comigo?", "Como peço para adotar?"]
    when "matches#index"
      ["Como estão minhas solicitações?", "Quantos pedidos posso fazer?"]
    when "matches#show"
      # com o nome do pet, para a IA não confundir com outra solicitação da pessoa
      pet = @match.pet
      ["O que acontece agora com #{pet.artigo} #{pet.nome}?", "Como me preparo para a visita d#{pet.artigo} #{pet.nome}?"]
    when "notifications#index"
      ["Como estão minhas solicitações?", "Como funciona a visita?"]
    when "configuracoes#show"
      ["Como mudo as respostas sobre a minha casa?", "Como recupero minha senha?"]
    when "adoptions#edit"
      ["Por que vocês perguntam sobre a minha casa?", "O que é a porcentagem de match?"]
    else
      ["Como funciona a adoção?", "Como funciona a visita?"]
    end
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
    # fetch_format e quality automáticos: o Cloudinary manda o formato e a compressão mais leves para o navegador
    opcoes = { width: largura, height: altura, crop: :fill, gravity: :auto, fetch_format: :auto, quality: :auto }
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
