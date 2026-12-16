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
end
