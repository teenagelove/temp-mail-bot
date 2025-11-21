module Config
  extend self

  # API Configuration
  MAIL_API_BASE_URL = "https://tempmail.plus/api/mails/"
  MAIL_DOMAIN       = "any.pink"

  # Bot Configuration
  def self.telegram_bot_token
    ENV["TELEGRAM_BOT_TOKEN"]?
  end
end
