# Demo script · 2 minutes 40 seconds

Prepare the submitted deployment signed out, the three fictional logins in README and a unique ticket title. Keep the address bar visible. Use password123 for each demo account.

## 0:00–0:15 · Introduce the problem

“This unofficial CSCI 3100 demo lets students track maintenance problems across campus. Each facility has a separate staff queue. I’ll follow one report from submission through a second repair request.”

## 0:15–0:45 · Submit and track

Sign in as reporter@example.com. Choose New request. Enter “Library pipe leak B12”, University Library, High and “Water is dripping under the sink beside room B12.” Submit and copy the detail URL.

“The ticket starts as Reported. I can edit my own report while it waits for assignment.” Open Requests, select University Library, High and Reported, then Filter. Show the matching ticket.

## 0:45–1:25 · Demonstrate a rejected action

Sign out. Sign in as library.staff@cuhk.edu.hk. Open the new ticket and click Assign to me. Enter “short” and click Resolve.

“The server rejected my five-character note. The status is still Assigned and the history has no resolution entry.”

Enter “Replaced the seal and tested for leaks.” Click Resolve. Show Resolved, the history, staff name and saved note.

## 1:25–1:55 · Reopen

Sign out. Sign in as reporter@example.com. Paste the copied URL. Click Reopen.

“Suppose the pipe leaks again. As the original reporter I can reopen the ticket. It is unassigned again, and the first repair note is still available in the history.”

## 1:55–2:25 · Prove facility isolation

Sign out and sign in as sports.staff@cuhk.edu.hk. Show the Sports Centre queue. Paste the Library URL.

“This account can see Sports Centre work. Even with the exact Library link, the server returns a 404 and reveals no ticket details.”

## 2:25–2:40 · Close

Show the test summary for the submitted revision.

“RSpec checks direct requests and state changes. Cucumber drives the user workflows, including the rejected resolution. SimpleCov enforces an 80 percent application Ruby line coverage threshold.”
