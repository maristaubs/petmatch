# especie, porte e idade procurados viram listas: dá para escolher mais de um
# lista vazia = tanto faz
class TrocaPreferenciasPorListas < ActiveRecord::Migration[8.1]
  def up
    add_column :adoptions, :especies, :string, array: true, default: [], null: false
    add_column :adoptions, :portes, :string, array: true, default: [], null: false
    add_column :adoptions, :idades, :string, array: true, default: [], null: false

    execute <<~SQL
      UPDATE adoptions SET
        especies = CASE WHEN especie_procurada IS NULL OR especie_procurada = 'tanto faz' THEN '{}' ELSE ARRAY[especie_procurada] END,
        portes   = CASE WHEN porte_procurado   IS NULL OR porte_procurado   = 'tanto faz' THEN '{}' ELSE ARRAY[porte_procurado] END,
        idades   = CASE WHEN idade_procurada   IS NULL OR idade_procurada   = 'tanto faz' THEN '{}' ELSE ARRAY[idade_procurada] END
    SQL

    remove_column :adoptions, :especie_procurada
    remove_column :adoptions, :porte_procurado
    remove_column :adoptions, :idade_procurada
  end

  def down
    add_column :adoptions, :especie_procurada, :string
    add_column :adoptions, :porte_procurado, :string
    add_column :adoptions, :idade_procurada, :string

    execute <<~SQL
      UPDATE adoptions SET
        especie_procurada = CASE WHEN cardinality(especies) = 1 THEN especies[1] ELSE 'tanto faz' END,
        porte_procurado   = CASE WHEN cardinality(portes)   = 1 THEN portes[1]   ELSE 'tanto faz' END,
        idade_procurada   = CASE WHEN cardinality(idades)   = 1 THEN idades[1]   ELSE 'tanto faz' END
    SQL

    remove_column :adoptions, :especies
    remove_column :adoptions, :portes
    remove_column :adoptions, :idades
  end
end
