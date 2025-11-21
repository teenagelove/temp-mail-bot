require "xml"

module ContentExtractor
  extend self

  def extract(html : String, subject : String) : String?
    doc = XML.parse_html(html)

    # Remove styles and scripts
    doc.xpath_nodes("//style").each(&.unlink)
    doc.xpath_nodes("//script").each(&.unlink)

    plain_text = doc.text
    full_text = "#{subject} #{plain_text}"

    # 1. Search for Code
    # Pattern 1: Explicit label "code: 123456"
    # We iterate matches to find one that isn't a common word like "code"
    full_text.scan(/(?:code|pin|password|verification)[\W\s]+([A-Z0-9]{4,8})\b/i).each do |match|
      candidate = match[1]
      # Filter out "code" itself if it was matched
      next if candidate.downcase == "code"
      return "🔐 **Verification Code:** `#{candidate}`"
    end

    # Pattern 2: Standalone 4-8 digits (very common for OTP)
    # We scan for digits that are not part of a larger number or word
    if match = full_text.match(/\b(\d{4,8})\b/)
      return "🔐 **Verification Code:** `#{match[1]}`"
    end

    # 2. Search for Link
    # We look for <a> tags with specific keywords
    links = doc.xpath_nodes("//a")
    keywords = ["verify", "confirm", "login", "sign in", "magic link", "activate", "registration"]

    target_link = links.find do |link|
      text = link.content.downcase
      href = link["href"]?
      href && !href.empty? && keywords.any? { |k| text.includes?(k) }
    end

    # Fallback: if only one link exists, it's likely the one
    if !target_link && links.size == 1
      target_link = links.first
    end

    if target_link && (href = target_link["href"]?)
      return "🔗 **Verification Link:**\n[#{target_link.content.strip}](#{href})"
    end

    # 3. Search for Raw URLs in text (Fallback for plain text emails)
    # Regex for http/https URLs
    url_regex = /https?:\/\/[^\s\)]+/
    urls = plain_text.scan(url_regex).map { |m| m[0] }

    verification_url = urls.find do |url|
      u = url.downcase
      keywords.any? { |k| u.includes?(k) } || u.includes?("token") || u.includes?("code=")
    end

    if verification_url
      return "🔗 **Verification Link:**\n[Link](#{verification_url})"
    end

    return nil
  end
end
