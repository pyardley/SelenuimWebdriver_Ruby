Then('the home page section {string} {string} link points to {string}') do |section_number, link_name, expected_url|
  index = section_number.to_i - 1
  sections = page.all('main > section', minimum: index + 1)
  section = sections[index]

  link = section.find('a', text: /#{Regexp.escape(link_name)}/i, match: :first)
  highlight(link, type: :verify)

  if expected_url.start_with?('http')
    expect(link[:href]).to eq(expected_url)
  else
    expect(URI.parse(link[:href]).request_uri).to eq(expected_url)
  end
end
