require "../spec_helper"

describe MailDetails do
  it "parses from JSON" do
    json = <<-JSON
    {
      "mail_id": 12345,
      "from_mail": "sender@example.com",
      "subject": "Hello",
      "date": "2023-10-01 10:00:00",
      "text": "Hello world"
    }
    JSON

    details = MailDetails.from_json(json)
    details.mail_id.should eq(12345)
    details.from_mail.should eq("sender@example.com")
    details.subject.should eq("Hello")
    details.text.should eq("Hello world")
  end
end
