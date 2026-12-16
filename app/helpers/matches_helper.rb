module MatchesHelper
  DIAS = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"]
  MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho",
           "agosto", "setembro", "outubro", "novembro", "dezembro"]

  # "quinta, 17 de dezembro"
  def dia_por_extenso(data)
    "#{DIAS[data.wday]}, #{data.day} de #{MESES[data.month - 1]}"
  end

  # "quinta, 17 de dezembro, às 14h"
  def visita_por_extenso(data)
    "#{dia_por_extenso(data)}, às #{data.hour}h"
  end

  # "hoje", "amanhã", "ontem" ou "17/12"
  def dia_curto(data)
    if data.to_date == Date.current
      "hoje"
    elsif data.to_date == Date.tomorrow
      "amanhã"
    elsif data.to_date == Date.yesterday
      "ontem"
    else
      data.strftime("%d/%m")
    end
  end

  # a visita não aconteceu e a pessoa precisa escolher outro dia
  def remarcar_visita?(match)
    match.status == "aceito" && match.data_visita.nil? &&
      match.notifications.where("texto LIKE ?", "A visita %não aconteceu%").exists?
  end

  # o topo da tela do pedido: título (com uma palavra em negrito), a frase de baixo
  # e quem aparece ao lado da foto do pet (ou nil). Os nomes já vêm escapados (h),
  # porque título e frase são mostrados como HTML
  def topo_do_pedido(match, sou_quem_cuida)
    pet = match.pet
    nome = h(pet.nome)
    artigo = pet.artigo
    quem_cuida = h(pet.user.nome_publico)
    quem_pediu = match.adoption.user
    ele = pet.sexo == "fêmea" ? "ela" : "ele"
    sou_quem_cuida ? topo_de_quem_cuida(match, pet, nome, artigo, ele, quem_pediu) : topo_de_quem_adota(match, pet, nome, artigo, quem_cuida, quem_pediu)
  end

  # card da lista: onde o pedido está e o texto do botão
  def onde_esta(match, sou_quem_cuida)
    quem_cuida = match.pet.user.nome_publico
    pessoa = match.adoption.user.nome
    if match.status == "pendente"
      sou_quem_cuida ? "Esperando a sua resposta" : "Esperando #{quem_cuida} responder"
    elsif match.visita_feita?
      sou_quem_cuida ? "Conte como foi a visita" : "Esperando #{quem_cuida} confirmar a adoção"
    elsif match.data_visita
      visita_por_extenso(match.data_visita).capitalize
    elsif remarcar_visita?(match)
      sou_quem_cuida ? "Esperando #{pessoa} escolher outro dia" : "A visita não aconteceu. Escolha outro dia"
    else
      sou_quem_cuida ? "Esperando #{pessoa} escolher o dia da visita" : "Falta escolher o dia da visita"
    end
  end

  # pedidos que esperam alguma coisa de quem está vendo a lista
  def esperando_por_mim?(match, sou_quem_cuida)
    if sou_quem_cuida
      match.status == "pendente" || match.visita_feita?
    else
      match.status == "aceito" && match.data_visita.nil?
    end
  end

  def proximo_passo(match, sou_quem_cuida)
    if match.status == "pendente"
      sou_quem_cuida ? "Responder" : "Ver solicitação"
    elsif match.visita_feita?
      sou_quem_cuida ? "Contar como foi" : "Ver solicitação"
    elsif match.data_visita
      "Ver a visita"
    else
      sou_quem_cuida ? "Ver solicitação" : "Escolher o dia"
    end
  end

  # linha dos adotados e das encerradas
  def como_terminou(match)
    pet = match.pet
    case match.status
    when "adotado" then "Adotad#{pet.artigo} em #{match.updated_at.strftime('%d/%m')}"
    when "não confirmado" then "Adoção não confirmada depois da visita"
    when "encerrado" then "Adotad#{pet.artigo} por outra pessoa"
    when "cancelado" then "#{match.adoption.user.nome} desistiu da adoção"
    when "recusado" then "Não aprovada por #{pet.user.nome_publico}"
    end
  end

  # a idade no feminino quando é fêmea: "Adulta", "Idosa", "Filhote"
  def idade_do_pet(pet)
    idade = pet.idade.to_s
    idade = idade.sub(/o\z/, "a") if pet.sexo == "fêmea" && idade != "filhote"
    idade.capitalize
  end

  private

  def topo_de_quem_adota(match, pet, nome, artigo, quem_cuida, quem_pediu)
    case match.status
    when "pendente"
      ["Solicitação <strong>enviada</strong>", "#{quem_cuida} vai ver suas respostas e o seu recado.", nil]
    when "aceito"
      if match.data_visita.nil? && remarcar_visita?(match)
        ["Escolha <strong>outro dia</strong>", "A visita não aconteceu. Sua solicitação continua aprovada.", pet.user]
      elsif match.data_visita.nil?
        ["É um <strong>match!</strong>", "#{quem_cuida} aprovou sua solicitação para conhecer #{artigo} #{nome}.", pet.user]
      elsif match.visita_feita?
        ["Visita <strong>feita</strong>", "#{quem_cuida} vai contar aqui se #{artigo} #{nome} vai para a sua casa.", pet.user]
      else
        ["Visita <strong>marcada</strong>", "Até lá, #{artigo} #{nome} sai da lista de pets.", pet.user]
      end
    when "recusado"
      ["Solicitação <strong>não aprovada</strong>", "#{quem_cuida} não aprovou a sua solicitação de adoção d#{artigo} #{nome}.", nil]
    when "adotado"
      ["#{artigo.upcase} <strong>#{nome}</strong> é #{pet.sexo == "fêmea" ? "sua" : "seu"}!", "#{quem_cuida} confirmou a adoção.", quem_pediu]
    when "não confirmado"
      ["Adoção <strong>não confirmada</strong>", "Depois da visita, a adoção d#{artigo} #{nome} não seguiu adiante.", nil]
    when "cancelado"
      ["Solicitação <strong>cancelada</strong>", "Você cancelou a solicitação para adotar #{artigo} #{nome}.", nil]
    else
      ["<strong>#{nome}</strong> encontrou outra casa", "#{artigo.upcase} #{nome} foi adotad#{artigo} por outra pessoa, e a sua solicitação foi encerrada.", nil]
    end
  end

  def topo_de_quem_cuida(match, pet, nome, artigo, ele, quem_pediu)
    pessoa = h(quem_pediu.nome)
    case match.status
    when "pendente"
      ["#{pessoa} quer adotar #{artigo} <strong>#{nome}</strong>", "Veja as respostas e o recado antes de responder.", quem_pediu]
    when "aceito"
      if match.data_visita.nil?
        ["Solicitação <strong>aprovada</strong>", "Agora #{pessoa} escolhe o dia da visita.", quem_pediu]
      elsif match.visita_feita?
        ["Como foi a <strong>visita?</strong>", "#{pessoa} visitou #{artigo} #{nome} #{visita_por_extenso(match.data_visita)}.", quem_pediu]
      else
        ["Visita <strong>marcada</strong>", "#{pessoa} vem #{visita_por_extenso(match.data_visita)}. Até lá, #{artigo} #{nome} não aparece na lista.", quem_pediu]
      end
    when "recusado"
      ["Solicitação <strong>não aprovada</strong>", "Você não aprovou a solicitação de #{pessoa}.", quem_pediu]
    when "adotado"
      ["#{artigo.upcase} <strong>#{nome}</strong> foi adotad#{artigo}", "#{ele.capitalize} foi para a casa de #{pessoa}.", quem_pediu]
    when "não confirmado"
      ["Adoção <strong>não confirmada</strong>", "#{artigo.upcase} #{nome} voltou para a lista de pets.", quem_pediu]
    when "cancelado"
      ["Solicitação <strong>cancelada</strong>", "#{pessoa} desistiu de adotar #{artigo} #{nome}.", quem_pediu]
    else
      ["Solicitação <strong>encerrada</strong>", "#{artigo.upcase} #{nome} foi adotad#{artigo} por outra pessoa.", quem_pediu]
    end
  end
end
