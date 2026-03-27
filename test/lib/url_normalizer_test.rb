require "test_helper"

class UrlNormalizerTest < ActiveSupport::TestCase
  test "leaves https:// URLs unchanged" do
    assert_equal "https://example.com", UrlNormalizer.call("https://example.com")
  end

  test "leaves http:// URLs unchanged" do
    assert_equal "http://example.com", UrlNormalizer.call("http://example.com")
  end

  test "prepends https:// to bare domain" do
    assert_equal "https://example.com", UrlNormalizer.call("example.com")
  end

  test "prepends https:// to domain with path" do
    assert_equal "https://example.com/path", UrlNormalizer.call("example.com/path")
  end

  test "is case-insensitive for existing scheme" do
    assert_equal "HTTPS://example.com", UrlNormalizer.call("HTTPS://example.com")
  end
end
