# GitHub Explorer

A small iOS app to search and browse GitHub repositories. Built with SwiftUI and Swift 6, 
strict concurrency on, no third-party libraries.

---

## How to Run

- Xcode 16 or later, iOS 18.x simulator works best (iPhone 16)
- Open `GithubExplorerApp.xcodeproj`
- Hit Cmd+R to build and run
- Cmd+U for tests

No API keys, no extra setup needed. GitHub's public search endpoint works without auth for this scope.

---

## Assumptions

- **iOS 15 minimum** — wanted `.task(id:)` and `refreshable` without worrying about availability checks everywhere. Could push to 17+ if `@Observable` and SwiftData were on the table.
- **No auth** — unauthenticated search gives you 10 req/min. That's tight, so I added a 500ms debounce to avoid burning through it while the user is still typing. There's also an explicit `rateLimitExceeded` error case so the user sees something useful instead of a generic failure.
- **In-memory image cache only** — `NSCache` wrapped in an actor, capped at 100 entries. It clears when the app is killed, which is fine for this use case. Didn't see a reason to write images to disk for a browsing app.
- **First 1,000 results only** — GitHub caps search pagination at 1,000 items regardless of `total_count`. The `hasMore` flag accounts for this.

---

## Questions I'd Have Asked

1. **Auth or no auth?** Even a personal access token in a config file would bump rate limits to 5,000/hr and make the app dramatically more usable in practice.
2. **iOS version floor?** iOS 17 would let me use `@Observable` (cleaner than `ObservableObject`) and SwiftData for persistence.
3. **Offline support?** Right now nothing is cached to disk. If users expect to open the app on a plane and still see their last search, that changes the storage approach.
4. **Sorting/filtering?** GitHub's API supports sorting by stars, forks, and update date. Worth exposing in the UI?
5. **Design specs?** I went with system defaults and adaptive dark/light. Happy to match a Figma file if one exists.

---

## What I'd Do with More Time

- **Persist recent searches to disk** — right now they survive app restarts via UserDefaults but a more structured approach (SwiftData) would be cleaner and support richer query history.
- **Pagination edge cases** — handle the GitHub 1,000 result cap with a visible message rather than silently stopping.
- **Skeleton loading states** — the current spinner works but per-cell shimmer placeholders feel more polished.
- **Network monitoring** — `NWPathMonitor` to show an offline banner instead of a failed request.

---

## Testing

Split into unit and UI layers.

**Unit tests** use a `MockURLProtocol` to intercept URLSession requests, so nothing hits the real 
GitHub API. Covers the API client (valid decode, 403 rate limit, bad JSON) and the ViewModel's 
initial state and loading behavior.

**UI tests** cover the basics: search field is present on launch, typing a query eventually 
shows results, tapping a row navigates to the detail screen, and the detail screen shows 
stats and the GitHub link. There's a fallback assertion in case the test runner hits the 
rate limit and gets the error state instead.

If I had more time I'd add tests for the pagination trigger logic.
