require "json"

class MailDetails
  include JSON::Serializable

  property mail_id : Int64
  property from_mail : String
  property subject : String
  property date : String
  property text : String
end
