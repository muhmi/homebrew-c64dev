# typed: strict
# frozen_string_literal: true

require "download_strategy"

# Uses gh authentication because private release URLs cannot be fetched anonymously.
class PrivateReleaseDownloadStrategy < CurlDownloadStrategy
  sig { override.params(url: String, timeout: T.nilable(T.any(Float, Integer))).returns(URLMetadata) }
  def resolve_url_basename_time_file_size(url, timeout: nil)
    [url, parse_basename(url), nil, nil, nil, false]
  end

  sig { override.params(url: String, resolved_url: String, timeout: T.nilable(T.any(Float, Integer))).void }
  def _fetch(url:, resolved_url:, timeout:)
    token = ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", nil)
    environment = token ? { "GH_TOKEN" => token } : {}
    match = %r{\Ahttps://github.com/muhmi/c64tools/releases/download/([^/]+)/([^/]+)\z}.match(url)
    raise ArgumentError, "unexpected private release URL" unless match

    args = ["release", "download", match[1], "--repo", "muhmi/c64tools",
            "--pattern", match[2], "--output", temporary_path.to_s]
    command! HOMEBREW_PREFIX/"bin/gh", args: args, env: environment, timeout: timeout
  end
end
