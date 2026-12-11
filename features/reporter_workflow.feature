Feature: Reporter submits and tracks maintenance requests
  As a reporter, I want to report facility issues and track their progress
  so that problems get fixed by the right team.

  Background:
    Given facility "University Library"
    And facility "Sports Centre"
    And a reporter "alice@example.com"
    And a staff user "library.staff@cuhk.edu.hk" at facility "University Library"

  Scenario: Submit a new maintenance request
    When "alice@example.com" signs in
    And they submit a request "Leaking ceiling" with priority "high" at facility "University Library"
    Then the request "Leaking ceiling" has status "reported"
    And the page shows "Leaking ceiling"

  Scenario: Track a request through the lifecycle as a reporter
    Given a reported request "Broken AC" for facility "University Library"
    And a staff user "ac.staff@cuhk.edu.hk" at facility "University Library"
    When "ac.staff@cuhk.edu.hk" signs in
    And they assign the request "Broken AC"
    Then the request "Broken AC" has status "assigned"

  Scenario: Reopen a resolved request
    Given a resolved request "Broken AC" for reporter "alice@example.com" at facility "University Library"
    When "alice@example.com" signs in
    And they reopen the request "Broken AC"
    Then the request "Broken AC" has status "reopened"
    And the page shows "Issue fixed and verified by the team."
    And the page shows "Unassigned"

  Scenario: Narrow my dashboard by facility, priority and status
    When "alice@example.com" signs in
    And they submit a request "Light A" with priority "high" at facility "University Library"
    And they submit a request "Light B" with priority "high" at facility "Sports Centre"
    And they submit a request "Light C" with priority "low" at facility "University Library"
    And they filter for high priority reported library requests
    Then the page shows "Light A"
    And the page does not show "Light B"
    And the page does not show "Light C"
