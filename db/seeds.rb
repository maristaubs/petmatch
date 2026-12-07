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
  user = User.create!(email: "ong#{index + 1}@petmatch.com", password: "123456", nome: Faker::Name.first_name)
  Organization.create!(user: user, nome: ong, sobre: "Resgata pets desde #{rand(2005..2022)}.")
  endereco_aleatorio(user, ruas)
  cuidadores << user
end

15.times do |index|
  user = User.create!(email: "protetor#{index + 1}@petmatch.com", password: "123456", nome: Faker::Name.name)
  endereco_aleatorio(user, ruas)
  cuidadores << user
end

puts "Criando quem quer adotar..."
ana = User.create!(email: "ana@petmatch.com", password: "123456", nome: "Ana")
casa_ana = Address.create!(user: ana, rua: "Rua Cardeal Arcoverde", numero: "800", cidade: "São Paulo", cep: "05407-001",
                           latitude: -23.5597, longitude: -46.6851)
Adoption.create!(
  user: ana, address: casa_ana,
  especie_procurada: "tanto faz", porte_procurado: "médio", idade_procurada: "adulto",
  tipo_moradia: "apartamento", tem_criancas: true, tem_cachorros: false, tem_gatos: false, distancia_maxima: 10
)

bruno = User.create!(email: "bruno@petmatch.com", password: "123456", nome: "Bruno")
casa_bruno = Address.create!(user: bruno, rua: "Rua Teodoro Sampaio", numero: "1000", cidade: "São Paulo", cep: "05406-050",
                             latitude: -23.5548, longitude: -46.6729)
sitio_bruno = Address.create!(user: bruno, rua: "Estrada do Embu", numero: "300", cidade: "Cotia", cep: "06713-100",
                              latitude: -23.6012, longitude: -46.8578)
# o Bruno tem dois pedidos: um gato para o apartamento e um cachorro grande para o sítio
Adoption.create!(
  user: bruno, address: casa_bruno,
  especie_procurada: "gato", porte_procurado: "pequeno", idade_procurada: "filhote",
  tipo_moradia: "apartamento", tem_criancas: false, tem_cachorros: false, tem_gatos: false, distancia_maxima: 10
)
Adoption.create!(
  user: bruno, address: sitio_bruno,
  especie_procurada: "cachorro", porte_procurado: "grande", idade_procurada: "adulto",
  tipo_moradia: "casa com quintal", tem_criancas: false, tem_cachorros: true, tem_gatos: false, distancia_maxima: 30
)

18.times do |index|
  user = User.create!(email: "adotante#{index + 1}@petmatch.com", password: "123456", nome: Faker::Name.name)
  casa = endereco_aleatorio(user, ruas)
  Adoption.create!(
    user: user, address: casa,
    especie_procurada: ["cachorro", "gato", "tanto faz"].sample,
    porte_procurado: ["pequeno", "médio", "grande"].sample,
    idade_procurada: ["filhote", "adulto", "idoso"].sample,
    tipo_moradia: ["apartamento", "casa", "casa com quintal"].sample,
    tem_criancas: [true, false].sample, tem_cachorros: [true, false].sample, tem_gatos: [true, false].sample,
    distancia_maxima: [5, 10, 20, 30].sample
  )
end

puts "Criando os pets..."
nomes = [
  "Marie", "Mel", "Lilica", "Bidu", "Luna", "Café", "Nina", "Tufão", "Paçoca", "Pipoca",
  "Amora", "Thor", "Frida", "Bolinha", "Pandora", "Chico", "Mingau", "Fumaça", "Pretinha", "Tobias",
  "Belinha", "Zeca", "Jujuba", "Sushi", "Pérola", "Caramelo", "Pingo", "Lola", "Bento", "Cacau",
  "Nescau", "Biscoito", "Mia", "Simba", "Fubá", "Toddy", "Princesa", "Rex", "Kiara", "Bob"
]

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

60.times do
  porte = ["pequeno", "médio", "grande"].sample
  Pet.create!(
    user: cuidadores.sample,
    nome: nomes.sample,
    especie: ["cachorro", "gato"].sample,
    porte: porte,
    idade: rand(1..15),
    sexo: ["macho", "fêmea"].sample,
    personalidade: personalidades.sample,
    vacinado: [true, true, false].sample,
    castrado: [true, true, false].sample,
    vermifugado: [true, true, false].sample,
    convive_com_criancas: [true, false].sample,
    convive_com_cachorros: [true, false].sample,
    convive_com_gatos: [true, false].sample,
    se_adapta_a_ape: porte != "grande",
    status: "disponível"
  )
end

puts "Pronto: #{User.count} usuários, #{Organization.count} ONGs, #{Adoption.count} pedidos de adoção e #{Pet.count} pets."
