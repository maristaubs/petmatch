class AddAcompanhamentoToMatches < ActiveRecord::Migration[8.1]
  def change
    add_column :matches, :motivo, :text
    add_column :matches, :respondido_em, :datetime
    add_column :matches, :perguntou_visita, :boolean, default: false
  end
end
