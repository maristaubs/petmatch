RubyLLM.configure do |config|
  config.openai_api_key = ENV["OPENAI_API_KEY"]
  config.default_model = "gpt-6-luna"
  # o Heroku corta o pedido em 30 segundos: se a IA demorar, o chat avisa antes disso
  config.request_timeout = 25
  config.max_retries = 0
end
