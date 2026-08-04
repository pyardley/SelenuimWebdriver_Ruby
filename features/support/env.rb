require 'capybara'
require 'capybara/cucumber'
require 'selenium-webdriver'
require 'rspec/expectations'
require 'axe-rspec'
require 'fileutils'

# ---------------------------------------------------------------------------
# Download directory – used by the resume download scenario.
# ---------------------------------------------------------------------------
DOWNLOAD_DIR = File.expand_path('../../downloads', __dir__)
FileUtils.mkdir_p(DOWNLOAD_DIR)

# ---------------------------------------------------------------------------
# Capybara / Selenium configuration
# ---------------------------------------------------------------------------
Capybara.app_host     = ENV.fetch('BASE_URL', 'http://localhost:4321')
Capybara.run_server   = false
Capybara.default_max_wait_time = 10

BROWSER  = ENV.fetch('BROWSER', 'chrome').to_sym
HEADLESS = ENV.fetch('HEADLESS', 'true') == 'true'
MOBILE   = ENV.fetch('MOBILE', 'false') == 'true'

Capybara.register_driver :selenium_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new') if HEADLESS
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--window-size=1440,1000')
  options.add_argument('--lang=en-GB')

  if MOBILE
    # Emulate Pixel 5 viewport/user-agent
    options.add_emulation(device_name: 'Pixel 5')
  end

  options.add_preference('download.default_directory', DOWNLOAD_DIR)
  options.add_preference('download.prompt_for_download', false)
  options.add_preference('download.directory_upgrade', true)
  options.add_preference('safebrowsing.enabled', true)
  options.add_preference('plugins.always_open_pdf_externally', true)
  options.add_preference('intl.accept_languages', 'en-GB,en')

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.register_driver :selenium_firefox do |app|
  options = Selenium::WebDriver::Firefox::Options.new
  options.add_argument('-headless') if HEADLESS
  options.add_preference('browser.download.folderList', 2)
  options.add_preference('browser.download.dir', DOWNLOAD_DIR)
  options.add_preference('browser.helperApps.neverAsk.saveToDisk', 'application/pdf,application/octet-stream')
  options.add_preference('pdfjs.disabled', true)
  options.add_preference('intl.accept_languages', 'en-GB,en')
  Capybara::Selenium::Driver.new(app, browser: :firefox, options: options)
end

Capybara.register_driver :selenium_edge do |app|
  options = Selenium::WebDriver::Edge::Options.new
  options.add_argument('--headless=new') if HEADLESS
  options.add_argument('--window-size=1440,1000')
  options.add_preference('download.default_directory', DOWNLOAD_DIR)
  options.add_preference('download.prompt_for_download', false)
  options.add_preference('plugins.always_open_pdf_externally', true)
  Capybara::Selenium::Driver.new(app, browser: :edge, options: options)
end

driver_name =
  case BROWSER
  when :firefox then :selenium_firefox
  when :edge    then :selenium_edge
  else               :selenium_chrome
  end

Capybara.default_driver = driver_name
Capybara.javascript_driver = driver_name

World(RSpec::Matchers)
World(Axe::Matchers)
World(Module.new do
  def mobile?
    MOBILE
  end

  def download_dir
    DOWNLOAD_DIR
  end
end)
