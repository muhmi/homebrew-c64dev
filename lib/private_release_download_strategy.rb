require "download_strategy"

class PrivateReleaseDownloadStrategy < CurlDownloadStrategy
  def resolve_url_basename_time_file_size(url, timeout: nil)
    [url, parse_basename(url), nil, nil, nil, false]
  end

  def _fetch(url:, resolved_url:, timeout:)
    token = ENV["HOMEBREW_GITHUB_API_TOKEN"]
    environment = token ? { "GH_TOKEN" => token } : {}
    match = %r{\Ahttps://github.com/muhmi/c64tools/releases/download/([^/]+)/([^/]+)\z}.match(url)
    raise ArgumentError, "unexpected private release URL" unless match

    command! HOMEBREW_PREFIX/"bin/gh", args: ["release", "download", match[1], "--repo", "muhmi/c64tools",
                          "--pattern", match[2], "--output", temporary_path.to_s],
                   env: environment, timeout: timeout
  end
end
