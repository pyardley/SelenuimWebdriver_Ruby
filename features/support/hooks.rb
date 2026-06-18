require 'fileutils'

# Per-scenario state – equivalent of the Playwright `fieldContext` and
# `lastDownload` fixtures. Avoids module-level mutable state so scenarios
# remain independent.
Before do |scenario|
  @field_context = nil
  @last_download = nil

  # Clean the download folder so each scenario starts with a known state.
  Dir.glob(File.join(DOWNLOAD_DIR, '*')).each { |f| File.delete(f) if File.file?(f) }

  if Demo.enabled?
    Video.start(scenario)
    show_chapter_title(scenario)
  end
end



After do |scenario|
  Video.stop(scenario)

  if scenario.failed?
    begin
      FileUtils.mkdir_p('reports/screenshots')
      safe_name = scenario.name.gsub(/[^0-9A-Za-z.\-]/, '_')[0, 100]
      path = "reports/screenshots/#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{safe_name}.png"
      page.save_screenshot(path)
      attach(path, 'image/png') if respond_to?(:attach)
    rescue StandardError => e
      warn "Failed to capture screenshot: #{e.message}"
    end
  end

  Capybara.reset_sessions!
end
