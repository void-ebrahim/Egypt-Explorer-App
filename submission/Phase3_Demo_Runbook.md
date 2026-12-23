# Egypt Explorer live demo

Use the signed Android APK. Before the presentation, verify the flow with two dedicated test accounts, the deployed trip functions, and a stable connection. Keep all test credentials off the slides, screenshots, and repository.

| Step | Show on the device | Evidence to collect after a successful run |
| --- | --- | --- |
| 1. Account | Sign up, sign in, close and reopen the app, then sign out and sign in again. | Sign-in and account screens, plus the main screen after relaunch. |
| 2. Explore | Filter by city and category, search in English and Arabic, and open a place and its map. | Results, details, and map. |
| 3. Personal data | Add and remove a favourite, mark a place visited, change profile preferences, and review notifications. | Updated favourites, visited state, preferences, and notification states. |
| 4. Manual trip | Create a dated trip, add stops, change a time, move or reorder a stop, and save. Reopen from My Trips, verify the order, then edit and delete the trip. | Trip editor, saved trip, reordered route, and delete confirmation. |
| 5. Generated trip | Generate a plan for a destination and budget. Review day stops, save the plan, reopen it, and show the route and navigation action. | Result, saved trip, the route, and the displayed travel estimate. |
| 6. Language and recovery | Switch the interface to Arabic. Check a narrow screen and show how the app recovers when a request fails. | Arabic RTL layout and a readable retry state. |
| 7. Account isolation | From account B, verify the test trip created by account A is unavailable. Return to A and verify it remains accessible. | A test log that records expected results and excludes credentials. |

Only record a feature as passed after completing it on the device. The current sign-in and create-account captures show the screens before authentication. Assign speaking parts after the feature checks and demo rehearsal.
