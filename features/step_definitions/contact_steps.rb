FieldContext = Struct.new(:input, :error_selector, keyword_init: true)

# -- Helpers ----------------------------------------------------------------

def fill_form_field(label, value)
  highlight(find_field(label))
  fill_in(label, with: value)
end

def set_field_context(input_label, error_id)
  @field_context = FieldContext.new(
    input: find_field(input_label),
    error_selector: "##{error_id}"
  )
end

def validation_message_for(input_element)
  highlight(input_element, type: :verify)
  page.execute_script('return arguments[0].validationMessage;', input_element)
end

def error_text
  return '' unless page.has_css?(@field_context.error_selector, wait: 0)

  error_element = page.find(@field_context.error_selector, visible: :all)
  highlight(error_element, type: :verify)
  error_element.text.to_s.strip
end

# -- Steps ------------------------------------------------------------------

When('the user enters name {string}') do |name|
  fill_form_field('Name', name)
  set_field_context('Name', 'name-error')
end

When('the user enters name {string} and email {string}') do |name, email|
  fill_form_field('Name',  name)
  fill_form_field('Email', email)
  set_field_context('Email', 'email-error')
end

When('the user enters name {string} and email {string} and subject {string}') do |name, email, subject|
  fill_form_field('Name',    name)
  fill_form_field('Email',   email)
  fill_form_field('Subject', subject)
  set_field_context('Subject', 'subject-error')
end

When('the user enters name {string} and email {string} and subject {string} and message {string}') do |name, email, subject, message|
  fill_form_field('Name',    name)
  fill_form_field('Email',   email)
  fill_form_field('Subject', subject)
  fill_form_field('Message', message)
  set_field_context('Message', 'message-error')
end

When('the user enters name {string} and email {string} and message {string}') do |name, email, message|
  fill_form_field('Name',    name)
  fill_form_field('Email',   email)
  fill_form_field('Message', message)
  set_field_context('Message', 'message-error')
end

When('the user clicks the Send Message button') do
  # Button text is " Send Message" (with leading space + icon) in the page under test.
  button = find('button', text: /Send Message/i, match: :first)
  highlight(button)
  button.click
end

Then('no error should be displayed') do
  raise 'No field context set - ensure a "When the user enters..." step ran before this assertion.' if @field_context.nil?

  expect(error_text).to eq('')
end

Then('the validation message matches {string}') do |expected_pattern|
  raise 'No field context set - ensure a "When the user enters..." step ran before this assertion.' if @field_context.nil?

  body = expected_pattern.start_with?('/') && expected_pattern.end_with?('/') ? expected_pattern[1..-2] : expected_pattern
  vm = validation_message_for(@field_context.input)
  expect(vm).to match(Regexp.new(body))
end

Then('error message {string} should be displayed') do |expected_error|
  raise 'No field context set - ensure a "When the user enters..." step ran before this assertion.' if @field_context.nil?

  if expected_error == 'No error expected'
    expect(error_text).to eq('')
    next
  end

  # Slight wait for any application-rendered error to appear.
  begin
    page.has_css?(@field_context.error_selector, wait: 1)
  rescue StandardError
    # ignore
  end

  actual_error = error_text

  if actual_error && !actual_error.empty?
    expect(actual_error).to eq(expected_error)
  else
    body = expected_error.start_with?('/') && expected_error.end_with?('/') ? expected_error[1..-2] : expected_error
    vm = validation_message_for(@field_context.input)
    expect(vm).to match(Regexp.new(body))
  end
end

Then('the user is redirected to {string}') do |expected_url|
  # Wait until the URL matches (external redirect).
  Timeout.timeout(Capybara.default_max_wait_time) do
    sleep 0.1 until page.current_url == expected_url
  end
  expect(page.current_url).to eq(expected_url)
end

Then('the email address is {string}') do |expected_email|
  link = find(:link, expected_email)
  expect(link).to be_visible
  expect(link[:href]).to eq("mailto:#{expected_email}")
end

Then('the LinkedIn link points to {string}') do |expected_url|
  link = find("a[aria-label='LinkedIn']", match: :first)
  expect(link[:href]).to eq(expected_url)
end

Then('the GitHub link points to {string}') do |expected_url|
  link = find("a[aria-label='GitHub']", match: :first)
  expect(link[:href]).to eq(expected_url)
end
