Faker::Config.locale = "pt-BR"

puts "Apagando os dados antigos..."
Match.destroy_all
Adoption.destroy_all
Pet.destroy_all
Address.destroy_all
Organization.destroy_all
User.destroy_all

# Ruas de verdade em São Paulo, com a latitude e a longitude de cada uma.
# Ficam fixas aqui para o seed não depender do OpenStreetMap.
ruas = {
  "Rua dos Pinheiros" => [-23.5673, -46.6868], "Rua Augusta" => [-23.5574, -46.6595],
  "Avenida Paulista" => [-23.5569, -46.6614], "Rua Harmonia" => [-23.5553, -46.6880],
  "Rua Fradique Coutinho" => [-23.5580, -46.6901], "Rua Cardeal Arcoverde" => [-23.5597, -46.6851],
  "Rua Teodoro Sampaio" => [-23.5548, -46.6729], "Rua Oscar Freire" => [-23.5671, -46.6644],
  "Rua Haddock Lobo" => [-23.5620, -46.6660], "Rua da Consolação" => [-23.5525, -46.6585],
  "Rua Vergueiro" => [-23.6092, -46.6118], "Rua Domingos de Morais" => [-23.5857, -46.6366],
  "Avenida Brigadeiro Faria Lima" => [-23.5807, -46.6850], "Rua Joaquim Floriano" => [-23.5848, -46.6756],
  "Rua Turiassu" => [-23.5327, -46.6711], "Rua Clélia" => [-23.5251, -46.6839],
  "Rua Aspicuelta" => [-23.5564, -46.6875], "Rua Mourato Coelho" => [-23.5569, -46.6922],
  "Avenida Pompeia" => [-23.5313, -46.6857], "Rua Tuim" => [-23.6034, -46.6719]
}

# cria um endereço numa rua sorteada da lista
def endereco_aleatorio(user, ruas)
  rua = ruas.keys.sample
  Address.create!(
    user: user, rua: rua, numero: rand(10..2000).to_s, cidade: "São Paulo", cep: Faker::Address.zip_code,
    latitude: ruas[rua][0], longitude: ruas[rua][1]
  )
end

ongs = [
  "ONG Patas Livres", "Abrigo Quatro Patas", "Instituto Cão Feliz", "ONG Bigodes", "Abrigo Lar Temporário",
  "ONG Focinho Amigo", "Instituto Miau", "ONG Segunda Chance", "Abrigo Rabo Abanando", "ONG Adote um Vira-lata",
  "Instituto Gato de Rua", "ONG Amor de Bicho", "Abrigo Casa dos Pets", "ONG Resgate Animal", "Instituto Pata Solidária"
]

puts "Criando quem cuida dos pets..."
cuidadores = []

ongs.each_with_index do |ong, index|
  # ONG recebe visita em horário fixo, como abrigo aberto ao público
  user = User.create!(email: "ong#{index + 1}@petmatch.com", password: "123456", nome: Faker::Name.first_name,
                      dias_visita: ["sábado", "domingo"], visita_das: 10, visita_ate: 16)
  Organization.create!(user: user, nome: ong, sobre: "Resgata pets desde #{rand(2005..2022)}.")
  endereco_aleatorio(user, ruas)
  cuidadores << user
end

15.times do |index|
  user = User.create!(email: "protetor#{index + 1}@petmatch.com", password: "123456", nome: "#{Faker::Name.first_name} #{Faker::Name.last_name}",
                      dias_visita: ["terça", "quinta", "sábado"], visita_das: 18, visita_ate: 21)
  endereco_aleatorio(user, ruas)
  cuidadores << user
end

puts "Criando quem quer adotar..."
ana = User.create!(email: "ana@petmatch.com", password: "123456", nome: "Ana")
casa_ana = Address.create!(user: ana, rua: "Rua Cardeal Arcoverde", numero: "800", cidade: "São Paulo", cep: "05407-001",
                           latitude: -23.5597, longitude: -46.6851)
Adoption.create!(
  user: ana, address: casa_ana,
  especies: [], portes: ["médio"], idades: ["adulto"],
  tipo_moradia: "apartamento", tem_criancas: true, tem_cachorros: false, tem_gatos: true, distancia_maxima: 10,
  horas_fora: 12, companhias: ["sofa", "brincadeira"]
)

bruno = User.create!(email: "bruno@petmatch.com", password: "123456", nome: "Bruno")
casa_bruno = Address.create!(user: bruno, rua: "Rua Teodoro Sampaio", numero: "1000", cidade: "São Paulo", cep: "05406-050",
                             latitude: -23.5548, longitude: -46.6729)
sitio_bruno = Address.create!(user: bruno, rua: "Estrada do Embu", numero: "300", cidade: "Cotia", cep: "06713-100",
                              latitude: -23.6012, longitude: -46.8578)
# o Bruno tem dois pedidos: um gato para o apartamento e um cachorro grande para o sítio
Adoption.create!(
  user: bruno, address: casa_bruno,
  especies: ["gato"], portes: [], idades: ["filhote"],
  tipo_moradia: "apartamento", tem_criancas: false, tem_cachorros: false, tem_gatos: false, distancia_maxima: 10,
  horas_fora: 12, companhias: ["sofa"]
)
Adoption.create!(
  user: bruno, address: sitio_bruno,
  especies: ["cachorro"], portes: ["grande"], idades: ["adulto"],
  tipo_moradia: "casa", tem_criancas: false, tem_cachorros: true, tem_gatos: false, distancia_maxima: 30,
  horas_fora: 4, companhias: ["aventura"]
)

18.times do |index|
  user = User.create!(email: "adotante#{index + 1}@petmatch.com", password: "123456", nome: "#{Faker::Name.first_name} #{Faker::Name.last_name}")
  casa = endereco_aleatorio(user, ruas)
  Adoption.create!(
    user: user, address: casa,
    especies: [["cachorro"], ["gato"], []].sample,
    portes: [["pequeno"], ["médio"], ["grande"], ["pequeno", "médio"], []].sample,
    idades: [["filhote"], ["adulto"], ["idoso"], ["filhote", "adulto"], []].sample,
    tipo_moradia: ["apartamento", "casa"].sample,
    tem_criancas: [true, false].sample, tem_cachorros: [true, false].sample, tem_gatos: [true, false].sample,
    distancia_maxima: [5, 10, 20, 30].sample,
    horas_fora: Adoption::HORAS_FORA.keys.sample,
    companhias: Adoption::COMPANHIAS.keys.sample(rand(1..2))
  )
end

puts "Criando os pets..."
nomes = [
  { nome: "Marie", especie: "gato", sexo: "fêmea" },
  { nome: "Mel", especie: "cachorro", sexo: "fêmea", porte: "médio", idade: "adulto" },
  { nome: "Lilica", especie: "cachorro", sexo: "fêmea", porte: "médio", idade: "idoso" },
  { nome: "Bidu", especie: "cachorro", sexo: "macho", porte: "grande" },
  { nome: "Luna", especie: "gato", sexo: "fêmea" },
  { nome: "Nina", especie: "gato", sexo: "fêmea" },
  { nome: "Tufão", especie: "cachorro", sexo: "macho" },
  { nome: "Paçoca", especie: "cachorro", sexo: "macho" },
  { nome: "Amora", especie: "gato", sexo: "fêmea" },
  { nome: "Thor", especie: "cachorro", sexo: "macho" },
  { nome: "Frida", especie: "gato", sexo: "fêmea" },
  { nome: "Pandora", especie: "gato", sexo: "fêmea" },
  { nome: "Chico", especie: "cachorro", sexo: "macho", porte: "grande" },
  { nome: "Mingau", especie: "gato", sexo: "macho" },
  { nome: "Pretinha", especie: "cachorro", sexo: "fêmea" },
  { nome: "Tobias", especie: "gato", sexo: "macho" },
  { nome: "Belinha", especie: "cachorro", sexo: "fêmea", porte: "grande" },
  { nome: "Zeca", especie: "cachorro", sexo: "macho" },
  { nome: "Jujuba", especie: "gato", sexo: "fêmea" },
  { nome: "Pérola", especie: "gato", sexo: "fêmea" },
  { nome: "Caramelo", especie: "cachorro", sexo: "macho", porte: "médio" },
  { nome: "Pingo", especie: "cachorro", sexo: "macho", idade: "adulto" },
  { nome: "Lola", especie: "gato", sexo: "fêmea" },
  { nome: "Bento", especie: "cachorro", sexo: "macho", porte: "médio" },
  { nome: "Cacau", especie: "gato", sexo: "fêmea" },
  { nome: "Mia", especie: "gato", sexo: "fêmea" },
  { nome: "Simba", especie: "gato", sexo: "macho" },
  { nome: "Toddy", especie: "cachorro", sexo: "macho", porte: "grande", idade: "adulto" },
  { nome: "Princesa", especie: "cachorro", sexo: "fêmea" },
  { nome: "Rex", especie: "cachorro", sexo: "macho", porte: "grande", idade: "adulto" },
  { nome: "Kiara", especie: "gato", sexo: "fêmea" },
  { nome: "Bob", especie: "cachorro", sexo: "macho" },
  { nome: "Ozzy", especie: "cachorro", sexo: "macho", porte: "médio" },
  { nome: "Tico", especie: "cachorro", sexo: "macho" },
  { nome: "Xani", especie: "gato", sexo: "fêmea" },
  { nome: "Boris", especie: "cachorro", sexo: "macho", porte: "médio" },
  { nome: "Brutus", especie: "cachorro", sexo: "macho", porte: "grande" },
  { nome: "Beethoven", especie: "cachorro", sexo: "macho" },
  { nome: "Mozart", especie: "gato", sexo: "macho" },
  { nome: "Junior", especie: "cachorro", sexo: "macho" },
  { nome: "Ruby", especie: "gato", sexo: "fêmea" },
  { nome: "Marley", especie: "cachorro", sexo: "macho" },
  { nome: "Sebastião", especie: "gato", sexo: "macho" },
  { nome: "Frajola", especie: "gato", sexo: "macho" },
  { nome: "Celso", especie: "cachorro", sexo: "macho" },
  { nome: "Mollie", especie: "cachorro", sexo: "fêmea" },
  { nome: "Eddie", especie: "cachorro", sexo: "macho" },
  { nome: "Candy", especie: "gato", sexo: "fêmea" },
  { nome: "Madona", especie: "gato", sexo: "fêmea" },
  { nome: "Dara", especie: "cachorro", sexo: "fêmea" },
  { nome: "Safira", especie: "gato", sexo: "fêmea" },
  { nome: "Magnus", especie: "cachorro", sexo: "macho" },
  { nome: "Hulk", especie: "cachorro", sexo: "macho" },
  { nome: "Romeu", especie: "gato", sexo: "macho" },
  { nome: "Meg", especie: "cachorro", sexo: "fêmea" },
  { nome: "Zeus", especie: "cachorro", sexo: "macho" },
  { nome: "Jade", especie: "gato", sexo: "fêmea" },
  { nome: "Chloe", especie: "gato", sexo: "fêmea" },
  { nome: "Fred", especie: "cachorro", sexo: "macho", porte: "pequeno" },
  { nome: "Maia", especie: "gato", sexo: "fêmea" }
]
# Mixa os nomes para evitar repetições entre os pets
nomes_disponiveis = nomes.shuffle

personalidades = [
  "Gosta de colo, de carinho atrás da orelha e de dormir perto da janela.",
  "Adora brincar de bolinha e segue a gente pela casa toda.",
  "Passa boa parte do dia dormindo e pede pouco: comida, água e um cantinho quente.",
  "Tem medo no começo. Depois que pega confiança, não sai do lado.",
  "Fica animado na hora do passeio e tranquilo dentro de casa. Já sabe andar na guia.",
  "Gosta de carinho quando quer e passa horas olhando a rua.",
  "Tem muita energia e ainda está aprendendo a fazer as necessidades no lugar certo.",
  "Precisa de espaço e de passeios longos todos os dias.",
  "Se dá bem com gente, com cachorro e com gato.",
  "Fica na dele com estranhos, mas é muito apegado a quem cuida."
]

recortes = YAML.load_file("db/fotos/recortes.yml")

nomes.each do |dados|
  # porte é só de cachorro
  # quem tem porte ou idade na lista acima já vem certo (combina com as fotos)
  porte = dados[:especie] == "cachorro" ? (dados[:porte] || ["pequeno", "médio", "grande"].sample) : nil
  pet = Pet.new(
    user: cuidadores.sample,
    nome: dados[:nome],
    especie: dados[:especie],
    porte: porte,
    idade: dados[:idade] || ["filhote", "adulto", "idoso"].sample,
    sexo: dados[:sexo],
    personalidade: personalidades.sample,
    vacinado: [true, true, false].sample,
    castrado: [true, true, false].sample,
    vermifugado: [true, true, false].sample,
    convive_com_criancas: [true, false].sample,
    convive_com_cachorros: [true, false].sample,
    convive_com_gatos: [true, false].sample,
    se_adapta_a_ape: porte != "grande",
    fica_sozinho: [*Pet::FICA_SOZINHO.keys, nil].sample,
    energia: Pet::ENERGIAS.sample,
    status: "disponível"
  )

  # fotos: tudo o que estiver na pasta db/fotos/nome-do-pet (ex.: db/fotos/mel)
  # entram antes de salvar, porque o pet precisa ter pelo menos uma foto
  Dir.glob("db/fotos/#{pet.nome.downcase}/*.{jpg,jpeg,png,webp}").sort.each do |arquivo|
    pet.photos.attach(io: File.open(arquivo), filename: File.basename(arquivo))
  end
  pet.save!

  # enquadramento de cada foto, para o corte mostrar o bicho em todos os tamanhos
  pet.photos.each do |foto|
    recorte = recortes["#{pet.nome.downcase}/#{foto.filename}"]
    pet.recortes[foto.key] = recorte if recorte
  end
  pet.save!
end

puts "Pronto: #{User.count} usuários, #{Organization.count} ONGs, #{Adoption.count} pedidos de adoção e #{Pet.count} pets."
