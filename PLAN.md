# Plan

## Approach

I will implement the modular shopping cart using Swift Package Manager, the existing public interfaces, and dependency injection.

- **CartDomain:** keep the domain independent of the other modules. I will implement cart operations, product validation, insertion order, quantity management, and safe subtotal calculations using integer cents.
- **CatalogData:** depend on `CartDomain` and implement local JSON decoding and an injected remote data source using `CatalogSource`. Both sources will preserve product order and propagate errors.
- **ShoppingApp:** depend on `CartDomain` and `CatalogData`. I will use the injected catalog source to manage catalogue state and delegate cart operations to the domain.
- **ShopDemo:** retain the supplied SwiftUI demonstration and use it to explore the implemented behaviour without introducing business logic into the interface.

I will preserve the starter's public declarations and the existing test target. Cart mutations will be validated before changing state. Subtotal calculations will detect arithmetic overflow rather than crash.

The shop will start with an empty cart and an idle catalogue. Each synchronous reload will expose the loading state before requesting products, then transition to a loaded or failed state without modifying the cart. The remote source will use its supplied fetch closure rather than a live network connection.

For the optional bonus, I will calculate the checkout total using an injected `DiscountStrategy`, validate the returned discount, and propagate subtotal errors.

## Milestones

- [x] Create and clone the repository, verify the Xcode environment, and run the starter tests.
- [x] Configure module dependencies and verify the package manifest and build.
- [ ] Implement cart operations, validation, insertion order, and overflow handling.
- [ ] Add unit tests for cart operations and edge cases.
- [ ] Implement local and remote catalogue sources.
- [ ] Add tests for JSON decoding, fetch invocation, and error propagation.
- [ ] Implement catalogue state management and cart coordination in `Shop`.
- [ ] Add tests for state transitions, injected sources, and cart preservation.
- [ ] Implement and test the optional discount strategy after the base requirements are complete.
- [ ] Run local verification and explore `ShopDemo` on macOS.
- [ ] Review GitHub Actions, the final Git diff, and submission evidence.
- [ ] Complete `AGENT_WORKLOG.md` with actual AI assistance, reviewed recommendations, decisions, and verification evidence.

## Verification Plan

I will test the following:

1. The package retains the required direct module dependencies and builds with the existing test target.
2. Adding products preserves first-addition order, increments the quantity of an identical product, and produces the correct subtotal. Removing items decrements quantities, removes empty lines, and places a re-added product at the end.
3. Invalid products, conflicting IDs, and unknown removals produce the expected errors without altering the cart. Zero prices and whitespace-only names remain valid. Arithmetic overflow produces `CartError.overflow`.
4. Local and remote sources decode ordered product arrays, including empty arrays, and propagate decoding errors. The remote source invokes its injected fetch closure once for each load and propagates transport failures.
5. The shop starts idle, exposes loading inside the source, and transitions to loaded or failed. Reloading preserves the cart. Adding uses the first matching product in a loaded catalogue; unavailable products produce the expected error, and removal works independently of catalogue state.
6. If the bonus is implemented, the strategy receives the subtotal once, valid discounts produce the expected checkout total, invalid discounts are rejected, and subtotal overflow is propagated.

I will keep the existing starter tests unchanged and add meaningful XCTest coverage for the published contract.

The initial verification was completed on 12 December 2026 using Xcode 26.3 and Swift 6.2.4 on an Apple silicon Mac. Before correcting the dependencies, the package failed to compile because `CatalogData` could not import `CartDomain`. After the manifest changes, `swift package dump-package` confirmed the required dependency structure and `swift build` succeeded in 5.59 seconds. Both starter tests executed, with three assertion failures caused by the remaining unimplemented behaviour.

The final verification commands will be:

```bash
swift package dump-package
swift build
swift test
swift run ShopDemo
```

Then I will confirm that the GitHub Actions run for the pushed commit is green.

## Scope

My first priority is to complete all 12 base points with a simple and maintainable implementation. The optional discount strategy bonus (4 points) will be implemented afterwards if the base requirements are complete