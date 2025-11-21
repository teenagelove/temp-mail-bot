require "./config"
require "./models/mail_list_item"
require "./models/mail_list_response"
require "./models/mail_details"
require "./services/mail_api"
require "./bot/handlers"

# TODO: Write documentation for `TempMailBot`
module App
  VERSION = "0.1.0"

  puts "--- Starting Temp Mail Bot ---"
  token = Config.telegram_bot_token

  if token.nil?
    puts "Error: TELEGRAM_BOT_TOKEN environment variable is not set"
    puts "Please run: export TELEGRAM_BOT_TOKEN=your_token"
    exit 1
  end

  bot = TempMailBot.new(bot_token: token)
  puts "Bot is running... Press Ctrl+C to stop."
  bot.poll
end
