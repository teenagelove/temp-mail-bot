require "./spec_helper"

describe ContentExtractor do
  describe "extract" do
    it "extracts labeled verification code" do
      html = "<html><body><p>Your verification code is: 123456</p></body></html>"
      result = ContentExtractor.extract(html, "Subject")
      result.should eq("🔐 **Verification Code:** `123456`")
    end

    it "extracts standalone numeric code" do
      html = "<html><body><p>Use this code to login: 987654</p></body></html>"
      result = ContentExtractor.extract(html, "Subject")
      result.should eq("🔐 **Verification Code:** `987654`")
    end

    it "extracts code from subject if not in body" do
      html = "<html><body><p>Hello user</p></body></html>"
      result = ContentExtractor.extract(html, "Code: 555555")
      result.should eq("🔐 **Verification Code:** `555555`")
    end

    it "extracts verification link from anchor tag" do
      html = "<html><body><a href='https://example.com/verify'>Verify Email</a></body></html>"
      result = ContentExtractor.extract(html, "Subject")
      result.should eq("🔗 **Verification Link:**\n[Verify Email](https://example.com/verify)")
    end

    it "extracts verification link based on keywords" do
      html = "<html><body><a href='https://example.com/login'>Sign in to App</a></body></html>"
      result = ContentExtractor.extract(html, "Subject")
      result.should eq("🔗 **Verification Link:**\n[Sign in to App](https://example.com/login)")
    end

    it "extracts raw verification URL when no anchor tags present" do
      html = "<html><body>Click here: https://example.com/confirm?token=abc</body></html>"
      result = ContentExtractor.extract(html, "Subject")
      result.should eq("🔗 **Verification Link:**\n[Link](https://example.com/confirm?token=abc)")
    end

    it "returns nil if no relevant content found" do
      html = "<html><body><p>Just a normal newsletter</p></body></html>"
      result = ContentExtractor.extract(html, "Newsletter")
      result.should be_nil
    end

    it "ignores style and script tags" do
      html = <<-HTML
      <html>
        <head><style>.code { color: red; }</style></head>
        <body>
          <script>console.log('123456')</script>
          <p>Real content</p>
        </body>
      </html>
      HTML
      result = ContentExtractor.extract(html, "Subject")
      result.should be_nil
    end
  end
end
