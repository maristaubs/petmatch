# porte é só de cachorro: os gatos ficam sem porte
class TiraPorteDosGatos < ActiveRecord::Migration[8.1]
  def up
    execute "UPDATE pets SET porte = NULL WHERE especie = 'gato'"
  end

  def down
    # não dá para saber o porte que os gatos tinham antes
  end
end
