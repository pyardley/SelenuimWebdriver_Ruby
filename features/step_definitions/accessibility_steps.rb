Then('the page has no accessibility violations') do
  expect(page).to be_axe_clean.according_to(:wcag2a, :wcag2aa, :wcag21aa)
end
