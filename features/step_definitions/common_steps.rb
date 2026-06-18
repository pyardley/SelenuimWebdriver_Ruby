Given('the user is on the {string} page') do |page_name|
  path = page_name.downcase == 'home' ? '/' : "/#{page_name.downcase}"
  visit(path)
end

Then('all the article links work') do
  articles = page.all('article', minimum: 1)

  articles.each_with_index do |_, i|
    # Re-query each iteration because navigating invalidates references.
    article     = page.all('article')[i]
    project_link = article.first('a')
    expected_href = project_link[:href]

    highlight(project_link)
    project_link.click

    expect(page).to have_current_path(/#{Regexp.escape(URI.parse(expected_href).path)}/)

    page.go_back
  end
end

Then('the page title contains {string}') do |expected_text|
  expect(page).to have_css('h1, h2, h3, h4, h5, h6', text: expected_text, wait: Capybara.default_max_wait_time)
end
