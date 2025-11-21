require "../spec_helper"

describe MailListItem do
  it "parses from JSON" do
    json = <<-JSON
    {
      "mail_id": 12345,
      "is_new": true
    }
    JSON

    item = MailListItem.from_json(json)
    item.mail_id.should eq(12345)
    item.is_new.should be_true
  end
end
