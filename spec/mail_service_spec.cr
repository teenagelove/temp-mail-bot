require "./spec_helper"

describe MailService do
  describe "generate_email" do
    it "should generate a valid email" do
      email = MailService.generate_email

      email.should be_a(String)
      email.should end_with("@any.pink")
      email.split("@").size.should be > 0
      email.should match(/^[a-zA-Z0-9._%+-]+@any\.pink$/)
    end
  end
end
