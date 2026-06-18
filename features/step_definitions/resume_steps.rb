require 'net/http'
require 'uri'

When('the user clicks the {string} link') do |link_name|
  # Ask the headless browser to allow downloads to our folder (harmless when
  # the driver ignores it or when running non-headless).
  browser = Capybara.current_session.driver.browser
  if browser.respond_to?(:execute_cdp)
    begin
      browser.execute_cdp(
        'Page.setDownloadBehavior',
        'behavior' => 'allow',
        'downloadPath' => DOWNLOAD_DIR
      )
    rescue StandardError
      # ignore - driver may not support CDP
    end
  end

  link = find('a', text: /#{Regexp.escape(link_name)}/i, match: :first)
  highlight(link)
  href = link[:href]

  # Playwright intercepts the browser-native `download` event; Selenium can't
  # do so reliably across headless/headful modes. We keep the click for
  # behavioural parity AND stream the file ourselves so the disk assertion
  # is deterministic.
  link.click

  begin
    uri = URI.parse(href)

    cookies = Capybara.current_session.driver.browser.manage.all_cookies
                      .map { |c| "#{c[:name]}=#{c[:value]}" }.join('; ')

    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https') do |http|
      request = Net::HTTP::Get.new(uri.request_uri)
      request['Cookie'] = cookies unless cookies.empty?
      http.request(request) do |response|
        raise "Unexpected status #{response.code} for #{href}" unless response.is_a?(Net::HTTPSuccess)

        target = File.join(DOWNLOAD_DIR, File.basename(uri.path))
        File.open(target, 'wb') do |f|
          response.read_body { |chunk| f.write(chunk) }
        end
        @last_download = target
      end
    end
  rescue StandardError => e
    warn "Direct download failed (#{e.message}); falling back to filesystem polling."
  end

  # Fallback: if the browser itself completed the download, pick it up.
  if @last_download.nil? || !File.exist?(@last_download)
    deadline = Time.now + 15
    until Time.now > deadline
      completed = Dir.children(DOWNLOAD_DIR).reject do |f|
        f.end_with?('.crdownload', '.part', '.tmp')
      end
      if completed.any?
        @last_download = File.join(DOWNLOAD_DIR, completed.first)
        break
      end
      sleep 0.25
    end
  end
end

Then('the resume file should be downloaded successfully') do
  expect(@last_download).not_to be_nil
  expect(File.basename(@last_download)).to include('paul-yardley-cv-2026.pdf')
  expect(File.exist?(@last_download)).to be(true)
  expect(File.size(@last_download)).to be > 0
end
