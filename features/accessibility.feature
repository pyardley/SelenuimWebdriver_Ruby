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
