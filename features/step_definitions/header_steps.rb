Then('the Header {string} link points to {string}') do |link_name, expected_url|
  if mobile? && link_name != 'Paul Yardley'
    menu_btn = find('#mobile-menu-btn')
    highlight(menu_btn)
    menu_btn.click
    mobile_menu = find('#mobile-menu')
    expect(mobile_menu).to be_visible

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
