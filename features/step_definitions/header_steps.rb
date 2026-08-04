def open_mobile_menu
  menu_btn = find('#mobile-menu-btn')
  highlight(menu_btn)
  menu_btn.click
  mobile_menu = find('#mobile-menu')
  expect(mobile_menu).to be_visible
  mobile_menu
end

Then('the Header {string} link points to {string}') do |link_name, expected_url|
  if mobile? && link_name != 'Paul Yardley'
    mobile_menu = open_mobile_menu

    link = mobile_menu.find(:link, link_name, match: :first)
    highlight(link, type: :verify)
    expect(link[:href]).to end_with(expected_url)
  else
    header = find('header')
    link = header.find(:link, link_name, match: :first)
    highlight(link, type: :verify)

    if expected_url.start_with?('http')
      expect(link[:href]).to eq(expected_url)
    else
      expect(URI.parse(link[:href]).request_uri).to eq(expected_url)
    end
  end
end

Then('theme defaults to light') do
  page.execute_script("localStorage.removeItem('theme');")
  visit(page.current_path)

  is_dark = page.execute_script("return document.documentElement.classList.contains('dark');")
  expect(is_dark).to eq(false)
end

When('the user toggles dark mode') do
  toggle_btn = find('#theme-toggle')
  highlight(toggle_btn)
  toggle_btn.click
end

# On desktop the nav links are already visible, so there is no menu to open -
# the page under test is unchanged and the accessibility check that follows
# simply re-verifies the baseline state.
When('the user opens the mobile navigation menu') do
  open_mobile_menu if mobile?
end
