Feature: Access control and organization isolation
  As the system, I must ensure users can only see and act on requests
  within their own facility or ownership scope, even via direct URLs.

  Background:
    Given facility "University Library"
    And facility "Sports Centre"
    And a reporter "alice@example.com"
    And a reporter "bob@example.com"
    And a staff user "library.staff@cuhk.edu.hk" at facility "University Library"
    And a staff user "sports.staff@cuhk.edu.hk" at facility "Sports Centre"

  Scenario: Staff cannot see another facility's queue
    Given a reported request "Library leak" for facility "University Library"
    And a reported request "Sports leak" for facility "Sports Centre"
    When "library.staff@cuhk.edu.hk" signs in
    Then the page shows "Library leak"
    And the page does not show "Sports leak"

  Scenario: A reporter cannot see another reporter's request
    Given a resolved request "Private AC" for reporter "alice@example.com" at facility "University Library"
    When "bob@example.com" signs in
    Then the page does not show "Private AC"
