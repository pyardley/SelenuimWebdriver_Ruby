Then('the Footer {string} link points to {string}') do |link_name, expected_url|
  footer = find('footer')
  link = footer.find('a', text: /#{Regexp.escape(link_name)}/i, match: :first)
  highlight(link, type: :verify)

  if expected_url.start_with?('http')
    expect(link[:href]).to eq(expected_url)
  else
    expect(URI.parse(link[:href]).request_uri).to eq(expected_url)
  end
end
