class AddHorasPorDiaToUsers < ActiveRecord::Migration[8.1]
  def change
    # true: um horário só para todos os dias (visita_das/visita_ate)
    # false: cada dia com o seu, em horas_por_dia: { "sábado" => [9, 12] }
    add_column :users, :mesmo_horario, :boolean, default: true, null: false
    add_column :users, :horas_por_dia, :jsonb, default: {}, null: false
  end
end
