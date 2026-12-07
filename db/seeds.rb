puts "Apagando os dados antigos..."
Match.destroy_all
Pet.destroy_all
User.destroy_all

puts "Criando quem cuida dos pets..."
patas_livres = User.create!(
  email: "pataslivres@petmatch.com", password: "123456",
  nome: "Fernanda", tipo: "cuidador", nome_organizacao: "ONG Patas Livres",
  sobre: "Resgata pets desde 2016.", cidade: "São Paulo", endereco: "Rua dos Pinheiros, 500, São Paulo"
)
quatro_patas = User.create!(
  email: "quatropatas@petmatch.com", password: "123456",
  nome: "Ricardo", tipo: "cuidador", nome_organizacao: "Abrigo Quatro Patas",
  sobre: "Abrigo com 40 cães e gatos esperando um lar.", cidade: "São Paulo", endereco: "Rua Augusta, 1200, São Paulo"
)
cao_feliz = User.create!(
  email: "caofeliz@petmatch.com", password: "123456",
  nome: "Paula", tipo: "cuidador", nome_organizacao: "Instituto Cão Feliz",
  sobre: "Cuida de cães resgatados da rua.", cidade: "São Paulo", endereco: "Avenida Paulista, 900, São Paulo"
)
carla = User.create!(
  email: "carla@petmatch.com", password: "123456",
  nome: "Carla M.", tipo: "cuidador",
  sobre: "Protetora independente.", cidade: "São Paulo", endereco: "Rua Harmonia, 300, São Paulo"
)
rafael = User.create!(
  email: "rafael@petmatch.com", password: "123456",
  nome: "Rafael M.", tipo: "cuidador",
  sobre: "Resgatou o Café na rua de casa.", cidade: "São Paulo", endereco: "Rua Fradique Coutinho, 150, São Paulo"
)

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
Pet.create!(
  user: patas_livres, nome: "Marie", especie: "gato", porte: "médio", idade: 11, sexo: "fêmea",
  personalidade: "Calma e carinhosa. Gosta de colo, de carinho atrás da orelha e de dormir perto da janela.",
  vacinado: true, castrado: true, vermifugado: true, convive_com_criancas: true,
  convive_com_cachorros: false, convive_com_gatos: true, se_adapta_a_ape: true, status: "disponível"
)
Pet.create!(
  user: quatro_patas, nome: "Mel", especie: "cachorro", porte: "pequeno", idade: 2, sexo: "fêmea",
  personalidade: "Agitada e brincalhona. Adora bolinha e segue a gente pela casa toda.",
  vacinado: true, castrado: true, vermifugado: true, convive_com_criancas: true,
  convive_com_cachorros: true, convive_com_gatos: false, se_adapta_a_ape: true, status: "disponível"
)
Pet.create!(
  user: carla, nome: "Lilica", especie: "cachorro", porte: "médio", idade: 14, sexo: "fêmea",
  personalidade: "Idosa e tranquila. Passa o dia dormindo e pede pouco: comida, água e um cantinho quente.",
  vacinado: true, castrado: true, vermifugado: true, convive_com_criancas: true,
  convive_com_cachorros: true, convive_com_gatos: true, se_adapta_a_ape: true, status: "disponível"
)
Pet.create!(
  user: patas_livres, nome: "Bidu", especie: "gato", porte: "pequeno", idade: 1, sexo: "macho",
  personalidade: "Curioso e medroso no começo. Depois que pega confiança, não sai do lado.",
  vacinado: true, castrado: false, vermifugado: true, convive_com_criancas: false,
  convive_com_cachorros: false, convive_com_gatos: true, se_adapta_a_ape: true, status: "disponível"
)
Pet.create!(
  user: cao_feliz, nome: "Luna", especie: "cachorro", porte: "médio", idade: 4, sexo: "fêmea",
  personalidade: "Animada na hora do passeio e calma dentro de casa. Já sabe andar na guia.",
  vacinado: true, castrado: true, vermifugado: true, convive_com_criancas: true,
  convive_com_cachorros: true, convive_com_gatos: false, se_adapta_a_ape: true, status: "disponível"
)
Pet.create!(
  user: rafael, nome: "Café", especie: "gato", porte: "pequeno", idade: 6, sexo: "macho",
  personalidade: "Independente. Gosta de carinho quando ele quer e de observar a rua pela janela.",
  vacinado: true, castrado: true, vermifugado: false, convive_com_criancas: true,
  convive_com_cachorros: false, convive_com_gatos: false, se_adapta_a_ape: true, status: "disponível"
)
Pet.create!(
  user: quatro_patas, nome: "Nina", especie: "cachorro", porte: "pequeno", idade: 1, sexo: "fêmea",
  personalidade: "Filhote cheia de energia. Ainda está aprendendo a fazer as necessidades no lugar certo.",
  vacinado: true, castrado: false, vermifugado: true, convive_com_criancas: true,
  convive_com_cachorros: true, convive_com_gatos: true, se_adapta_a_ape: true, status: "disponível"
)
Pet.create!(
  user: cao_feliz, nome: "Tufão", especie: "cachorro", porte: "grande", idade: 3, sexo: "macho",
  personalidade: "Grandão e dócil. Precisa de espaço e de passeios longos todos os dias.",
  vacinado: true, castrado: true, vermifugado: true, convive_com_criancas: true,
  convive_com_cachorros: true, convive_com_gatos: false, se_adapta_a_ape: false, status: "disponível"
)

puts "Pronto: #{User.count} usuários e #{Pet.count} pets."
