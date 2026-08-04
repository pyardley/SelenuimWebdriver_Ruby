@accessibility
Feature: Accessibility
  As a visitor to the website
  I want every page to meet WCAG 2.1 AA accessibility standards
  So that the site is usable by people relying on assistive technology

  Scenario Outline: "<page>" page has no accessibility violations
    Given the user is on the "<page>" page
    Then the page has no accessibility violations

    Examples:
      | page      |
      | home      |
      | about     |
      | skills    |
      | portfolio |
      | blog      |
      | resume    |
      | contact   |

  Scenario: Contact form validation errors have no accessibility violations
    Given the user is on the "contact" page
    When the user clicks the Send Message button
    Then the page has no accessibility violations

  Scenario: Dark mode has no accessibility violations
    Given the user is on the "home" page
    When the user toggles dark mode
    Then the page has no accessibility violations

  # Run with MOBILE=true for this scenario to actually open the hamburger
  # menu - see the "Run with mobile emulation" section of the README.
  Scenario: Mobile navigation menu has no accessibility violations
    Given the user is on the "home" page
    When the user opens the mobile navigation menu
    Then the page has no accessibility violations
