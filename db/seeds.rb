Faker::Config.locale = "pt-BR"

puts "Apagando os dados antigos..."
Match.destroy_all
Pet.destroy_all
User.destroy_all

# Ruas de verdade em São Paulo, para o mapa e a distância funcionarem depois
ruas = [
  "Rua dos Pinheiros", "Rua Augusta", "Avenida Paulista", "Rua Harmonia", "Rua Fradique Coutinho",
  "Rua Cardeal Arcoverde", "Rua Teodoro Sampaio", "Rua Oscar Freire", "Rua Haddock Lobo", "Rua da Consolação",
  "Rua Vergueiro", "Rua Domingos de Morais", "Avenida Brigadeiro Faria Lima", "Rua Joaquim Floriano", "Rua Turiassu",
  "Rua Clélia", "Rua Aspicuelta", "Rua Mourato Coelho", "Avenida Pompeia", "Rua Tuim"
]

ongs = [
  "ONG Patas Livres", "Abrigo Quatro Patas", "Instituto Cão Feliz", "ONG Bigodes", "Abrigo Lar Temporário",
  "ONG Focinho Amigo", "Instituto Miau", "ONG Segunda Chance", "Abrigo Rabo Abanando", "ONG Adote um Vira-lata",
  "Instituto Gato de Rua", "ONG Amor de Bicho", "Abrigo Casa dos Pets", "ONG Resgate Animal", "Instituto Pata Solidária"
]

puts "Criando quem cuida dos pets..."
cuidadores = []

ongs.each_with_index do |ong, index|
  cuidadores << User.create!(
    email: "ong#{index + 1}@petmatch.com", password: "123456",
    nome: Faker::Name.first_name, tipo: "cuidador", nome_organizacao: ong,
    sobre: "Resgata pets desde #{rand(2005..2022)}.",
    cidade: "São Paulo", endereco: "#{ruas.sample}, #{rand(10..2000)}, São Paulo"
  )
end

15.times do |index|
  cuidadores << User.create!(
    email: "protetor#{index + 1}@petmatch.com", password: "123456",
    nome: Faker::Name.name, tipo: "cuidador",
    sobre: "Protetor independente.",
    cidade: "São Paulo", endereco: "#{ruas.sample}, #{rand(10..2000)}, São Paulo"
  )
end

puts "Criando quem quer adotar..."
User.create!(
  email: "ana@petmatch.com", password: "123456",
  nome: "Ana", tipo: "adotante", cidade: "São Paulo", endereco: "Rua Cardeal Arcoverde, 800, São Paulo",
  especie_procurada: "tanto faz", porte_procurado: "médio", idade_procurada: "adulto",
  tipo_moradia: "apartamento", tem_criancas: true, tem_cachorros: false, tem_gatos: false, distancia_maxima: 10
)
User.create!(
  email: "bruno@petmatch.com", password: "123456",
  nome: "Bruno", tipo: "adotante", cidade: "São Paulo", endereco: "Rua Teodoro Sampaio, 1000, São Paulo",
  especie_procurada: "cachorro", porte_procurado: "grande", idade_procurada: "filhote",
  tipo_moradia: "casa com quintal", tem_criancas: false, tem_cachorros: true, tem_gatos: false, distancia_maxima: 20
)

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

puts "Pronto: #{User.count} usuários e #{Pet.count} pets."
