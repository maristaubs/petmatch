module NotificationsHelper
  # "agora", "há 20 min", "há 3 h", "ontem" ou "08/12"
  def quando(data)
    minutos = ((Time.current - data) / 60).to_i
    return "agora" if minutos < 1
    return "há #{minutos} min" if minutos < 60
    return "há #{minutos / 60} h" if data.to_date == Date.current
    return "ontem" if data.to_date == Date.yesterday

    data.strftime("%d/%m")
  end

  # a outra pessoa do aviso: para quem cuida, quem pediu; para quem adota, quem cuida
  def outra_pessoa(notification)
    match = notification.match
    notification.user == match.pet.user ? match.adoption.user : match.pet.user
  end

  # o texto do aviso com o nome do pet e da pessoa em negrito
  def texto_do_aviso(notification)
    pessoa = outra_pessoa(notification)
    nomes = [notification.match.pet.nome, pessoa.nome, pessoa.nome_publico].uniq
    highlight(notification.texto, nomes, highlighter: '<b>\1</b>')
  end
end
