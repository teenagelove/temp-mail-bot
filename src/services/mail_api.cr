require "halite"
require "json"
require "../models/mail_list_item"
require "../models/mail_list_response"
require "../models/mail_details"

module MailService
  def self.generate_email : String
    local_part = Random::Secure.hex(5)
    domain_part = Config::MAIL_DOMAIN.sample
    return "#{local_part}@#{domain_part}"
  end

  def self.get_mail_list(address : String) : MailListResponse?
    response = Halite.get(Config::MAIL_API_BASE_URL, params: {"email" => address})

    if response.status_code == 200
      return MailListResponse.from_json(response.body)
    end

    return nil
  rescue ex
    puts "⚠️ List API Error: #{ex.message}"
    return nil
  end

  def self.get_message_details(id : Int64, email : String) : MailDetails?
    url = "#{Config::MAIL_API_BASE_URL}#{id}"

    response = Halite.get(url, params: {"email" => email})

    if response.status_code == 200
      return MailDetails.from_json(response.body)
    end

    return nil
  rescue ex
    puts "⚠️ Detail API Error: #{ex.message}"
    return nil
  end
end
