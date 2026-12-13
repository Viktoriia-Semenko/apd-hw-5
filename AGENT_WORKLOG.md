# Agent worklog

**AI tool:** ChatGPT (GPT-6.2)

| Date | Tool / model | Task or recommendation | My review and decision | Evidence |
| --- | --- | --- | --- | --- |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** How should `PublicTests.testAddingSameProductIncrementsQuantity` verify both quantity and subtotal in `Cart.swift`? ChatGPT recommended adding the same product twice and checking the complete cart line and subtotal in cents. | The existing starter test is retained. The cart implementation was integrated and the starter cart test passed locally. | `Sources/CartDomain/Cart.swift`; `Tests/ArchitectureTests/PublicTests.swift` — `testAddingSameProductIncrementsQuantity`; local run at 18:04 passed, confirming quantity 2 and subtotal 250. |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** How can `PublicTests.testInjectedCatalogPopulatesShop` verify `Shop.reload()` without a live API? ChatGPT recommended injecting a deterministic `CatalogSource`, calling `reload()`, and checking the loaded state against the supplied products. | The existing starter test is retained. Verification of the shop implementation is pending. | `Sources/ShoppingApp/Shop.swift`; `Tests/ArchitectureTests/PublicTests.swift` — `testInjectedCatalogPopulatesShop`; initial run returned `.idle` instead of `.loaded`. |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** How can `CartDomainTests` verify that invalid products leave the cart unchanged? ChatGPT recommended using `XCTAssertThrowsError` and comparing the cart lines before and after the failed operation. | I retained this testing approach and confirmed that the cart state remained unchanged in the local test. | `CartDomainTests.swift` — `testInvalidProductsLeaveCartUnchanged` passed. |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** How should `subtotalCents()` be tested for integer overflow? ChatGPT recommended using `Int.max` to exercise multiplication and addition overflow separately. | I retained both overflow scenarios and confirmed that the corresponding tests passed locally. | `CartDomainTests.swift` — `testSubtotalMultiplicationOverflow` and `testSubtotalAdditionOverflow`; all 8 cart tests passed. |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** Should `LocalCatalog.load()` validate product prices and names after decoding JSON? ChatGPT recommended limiting this method to Codable decoding, preserving the original array order and leaving business validation to `CartDomain`. | I retained this separation of responsibilities and confirmed that the local decoding and validation-boundary tests passed. | `Sources/CatalogData/Catalog.swift`; `CatalogDataTests.swift` — `testLocalDecodesProductsInOriginalOrder` and `testLocalDoesNotApplyCartValidation`. |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** How can `RemoteCatalog.load()` be tested for exactly one fetch per invocation without a network request? ChatGPT recommended injecting a closure with a call counter, invoking load repeatedly and checking that transport and decoding errors propagate without retries. | I retained this approach and confirmed that the remote catalogue tests passed locally, including both error scenarios. | `CatalogDataTests.swift` — `testRemoteFetchesExactlyOncePerLoadAndDoesNotCache`, `testRemotePropagatesTransportErrorWithoutRetry`, `testRemotePropagatesDecodingErrorWithoutRetry`; 7/7 catalogue tests passed. |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** How can `ShopTests` verify that `reload()` exposes the loading state before calling the source? ChatGPT recommended observing the shop inside an injected source closure and counting calls across repeated reloads. | I retained this testing approach and confirmed that the loading state and call count were verified locally. | `Shop.swift`; `ShopTests.swift` — `testReloadExposesLoadingAndCallsSourceOncePerReload` passed. |
| 2026-12-12 | ChatGPT (GPT-6.2) | **Retrospective review question:** How should the tests verify that `Shop.reload()` preserves the cart on failure and recovery? ChatGPT recommended using a controllable source, checking cart contents after failure, then reloading through the same source and checking recovery. | I retained the failure and recovery scenarios and confirmed that both cart preservation tests passed locally. | `ShopTests.swift` — `testFailurePreservesCartAndRecoveryUsesSameSource`, `testReloadPreservesCartAndMissingProductCannotBeAdded`; all 8 shop tests passed. |
| 2026-12-13 | ChatGPT (GPT-6.2) | **Retrospective review question:** How can `DiscountStrategyTests` verify that `checkoutTotal(cart:strategy:)` passes the correct subtotal to the injected strategy exactly once? ChatGPT recommended a recording strategy that captures its input and call count, followed by assertions on the returned total. | I retained this approach and confirmed that the subtotal and invocation count were verified locally. | `Sources/CartDomain/Cart.swift`; `Tests/ArchitectureTests/DiscountStrategyTests.swift` — `testInjectedStrategyReceivesSubtotalExactlyOnce` passed. |
| 2026-12-13 | ChatGPT (GPT-6.2) | **Retrospective review question:** How should `checkoutTotal(cart:strategy:)` handle invalid discounts and subtotal overflow? ChatGPT recommended testing negative and excessive discounts separately, and verifying that the strategy is not invoked when subtotal calculation throws. | I retained these boundary and error scenarios and verified the results locally. All eight discount strategy tests passed. | `DiscountStrategyTests.swift` — `testNegativeDiscountThrows`, `testDiscountGreaterThanSubtotalThrows`, `testSubtotalMultiplicationOverflowSkipsStrategy`, `testSubtotalAdditionOverflowSkipsStrategy`. |


## Final review

**Local test command and latest result:**

```bash
swift test
```

**Full local regression (13 December 2026, 09:53): PASSED.**

| Test suite | Passed | Failures |
| --- | ---: | ---: |
| CartDomainTests | 8/8 | 0 |
| CatalogDataTests | 7/7 | 0 |
| ShopTests | 8/8 | 0 |
| DiscountStrategyTests | 8/8 | 0 |
| PublicTests | 2/2 | 0 |
| **Total** | **33/33** | **0** |

The full XCTest run completed at 09:53:07 on 13 December 2026, reporting 0.004 seconds of test execution and 0.007 seconds for the All tests suite. All eight bonus tests passed in isolation and in the full regression.