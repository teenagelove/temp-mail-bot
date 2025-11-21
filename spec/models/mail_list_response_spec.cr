require "../spec_helper"

describe MailListResponse do
  it "parses from JSON" do
    json = <<-JSON
    {
      "mail_list": [
        {
          "mail_id": 12345,
          "is_new": true
        }
      ]
    }
    JSON

    response = MailListResponse.from_json(json)
    response.mail_list.size.should eq(1)
    response.mail_list.first.mail_id.should eq(12345)
  end
end
