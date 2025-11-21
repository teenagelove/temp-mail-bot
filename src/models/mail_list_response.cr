require "json"
require "./mail_list_item"

class MailListResponse
  include JSON::Serializable

  property mail_list : Array(MailListItem)
end
