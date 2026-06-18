Given('I navigate to the Swag Labs login page') do
  visit 'https://www.saucedemo.com/'
end

Then('the login form is displayed with username, password and login button') do
  expect(page).to have_field('Username')
  expect(page).to have_field('Password')
  expect(page).to have_button('Login')
end

When('I log in as {string} with password {string}') do |username, password|
  highlight(find_field('Username'))
  fill_in 'Username', with: username
  highlight(find_field('Password'))
  fill_in 'Password', with: password
  login_button = find_button('Login')
  highlight(login_button)
  login_button.click
end

Then('I am on the inventory page') do
  expect(page).to have_current_path('/inventory.html')
end

Then('the page heading reads {string}') do |heading|
  expect(page).to have_css('.title', text: heading)
end

Then('six product cards are visible') do
  expect(page).to have_css('.inventory_item', count: 6)
end
