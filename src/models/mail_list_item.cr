require "json"

class MailListItem
  include JSON::Serializable

  property mail_id : Int64
  property is_new : Bool
end
