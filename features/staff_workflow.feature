Feature: Staff triage and resolve requests
  As a facility staff member, I want to assign and resolve requests in my facility
  so that maintenance work is tracked end to end.

  Background:
    Given facility "University Library"
    And facility "Sports Centre"
    And a reporter "alice@example.com"
    And a staff user "library.staff@cuhk.edu.hk" at facility "University Library"

  Scenario: Assign and resolve a request
    Given a reported request "Broken lift" for facility "University Library"
    When "library.staff@cuhk.edu.hk" signs in
    And they assign the request "Broken lift"
    Then the request "Broken lift" has status "assigned"
    When they resolve the request "Broken lift" with note "Fixed the lift completely"
    Then the request "Broken lift" has status "resolved"

  Scenario: Resolution requires a sufficiently detailed note
    Given an assigned request "Broken AC" for facility "University Library"
    When "library.staff@cuhk.edu.hk" signs in
    And they try to resolve "Broken AC" with note "short"
    Then the request "Broken AC" has status "assigned"
    And the page shows "Resolution note (10+ chars) is required"
