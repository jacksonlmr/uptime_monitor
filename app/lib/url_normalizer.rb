module UrlNormalizer
  def self.call(url)
    return url if url.match?(/\Ahttps?:\/\//i)
    "https://#{url}"
  end
end
