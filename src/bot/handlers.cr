require "tourmaline"
require "../services/mail_api"
require "../services/content_extractor"

class TempMailBot < Tourmaline::Client
  getter user_emails = Hash(Int64, String).new

  def initialize(bot_token : String)
    super(bot_token: bot_token)

    cmd "start" do |ctx|
      ctx.reply("Hello! I am TempMail Bot.\nUse /new to get a temporary email address.")
    end

    cmd "new" do |ctx|
      email = MailService.generate_email

      if message = ctx.message
        chat_id = message.chat.id

        user_emails[chat_id] = email

        puts "Log: New email generated for user #{chat_id}: #{email}"

        ctx.reply("Your temporary email:\n`#{email}`\n\nWaiting for new messages . . .", parse_mode: Tourmaline::ParseMode::Markdown)
      end
    end

    spawn do
      loop do
        check_all_inboxes
        sleep 10.seconds
      end
    end
  end

  private def cmd(command_name : String, &block : Tourmaline::Context ->)
    register Tourmaline::CommandHandler.new(command_name, &block)
  end

  private def check_all_inboxes
    return if user_emails.empty?

    user_emails.each do |chat_id, email|
      list_response = MailService.get_mail_list(email)
      next unless list_response

      # Process only new messages
      new_messages = list_response.mail_list.select(&.is_new)

      new_messages.each do |message|
        puts "Log: Fetching details for message #{message.mail_id}..."
        details = MailService.get_message_details(message.mail_id, email)

        if details
          send_email_to_user(chat_id, details)
        else
          puts "⚠️ Failed to load body for #{message.mail_id}"
        end
      end
    end
  rescue ex
    puts "⚠️ Background Loop Error: #{ex.message}"
  end

  private def send_email_to_user(chat_id : Int64, msg : MailDetails)
    puts "Log: Sending from #{msg.from_mail} email #{msg.mail_id} to user #{chat_id}"

    formatted_date = begin
      Time.parse(msg.date, "%a, %d %b %Y %H:%M:%S %z", Time::Location::UTC)
        .to_local.to_s("%d.%m.%Y %H:%M")
    rescue
      msg.date
    end

    raw_text = msg.text || ""
    smart_content = ContentExtractor.extract(raw_text, msg.subject)

    if smart_content
      text = <<-MSG
      📩 **New Message!**
      
      **From:** #{msg.from_mail}
      **Subject:** #{msg.subject}
      **Time:** #{formatted_date}
      
      -------------------
      
      #{smart_content}
      MSG

      send_message(chat_id, text, parse_mode: Tourmaline::ParseMode::Markdown)
    else
      puts "Log: No code or link found in message #{msg.mail_id}. Skipping."
    end
  rescue ex
    puts "⚠️ Error sending email #{msg.mail_id} to user #{chat_id}: #{ex.message}"
  end
end
