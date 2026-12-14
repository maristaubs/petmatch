class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :home, :perguntas ]

  def home
  end

  def perguntas
    @grupos = YAML.load_file(Rails.root.join("config/perguntas_frequentes.yml"))
  end
end
