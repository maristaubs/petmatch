class AddHorariosDeVisitaToUsers < ActiveRecord::Migration[8.1]
  def change
    # dias da semana em que quem cuida recebe visita, ex.: ["sábado", "domingo"]
    add_column :users, :dias_visita, :string, array: true, default: [], null: false
    # janela de horário, em horas cheias: das 10 às 16
    add_column :users, :visita_das, :integer
    add_column :users, :visita_ate, :integer
  end
end
