require "./spec_helper"

describe MailService do
  describe "generate_email" do
    it "should generate a valid email" do
      email = MailService.generate_email
      parts = email.split("@")

      email.should be_a(String)
      parts.size.should eq(2)

      domain = parts[1]
      Config::MAIL_DOMAIN.should contain(domain)
    end
  end
end
