module PetsHelper
  # abas de Meus pets
  ABAS_MEUS_PETS = [["todos", "Todos"], ["disponivel", "Disponíveis"], ["visita", "Visitas"],
                    ["pausado", "Pausados"], ["adotado", "Adotados"]]

  # a aba em que o pet aparece
  def aba_do_pet(pet)
    if pet.status == "adotado"
      "adotado"
    elsif pet.status == "visita marcada"
      "visita"
    elsif pet.status == "pausado"
      "pausado"
    else
      "disponivel"
    end
  end

  # o nome do estágio na etiqueta do card, igual ao das abas
  def estagio_do_pet(pet)
    nomes = { "disponivel" => "Disponível", "visita" => "Visita",
              "pausado" => "Pausad#{pet.artigo}", "adotado" => "Adotad#{pet.artigo}" }
    nomes[aba_do_pet(pet)]
  end
end
