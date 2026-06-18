@smoke @login
Feature: Login
  As a registered user
  I want to log in with valid credentials
  So that I can access the product inventory

  Scenario: Valid credentials log in successfully
    Given I navigate to the Swag Labs login page
    Then the login form is displayed with username, password and login button
    When I log in as "standard_user" with password "secret_sauce"
    Then I am on the inventory page
    And the page heading reads "Products"
    And six product cards are visible
