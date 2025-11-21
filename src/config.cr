module Config
  extend self

  # API Configuration
  MAIL_API_BASE_URL = "https://tempmail.plus/api/mails/"
  MAIL_DOMAIN       = [
    "mailto.plus",
    "fexpost.com",
    "fexbox.org",
    "rover.info",
    "chitthi.in",
    "fextemp.com",
    "any.pink",
    "merepost.com",
  ]

  # Bot Configuration
  def self.telegram_bot_token
    ENV["TELEGRAM_BOT_TOKEN"]?
  end
end
