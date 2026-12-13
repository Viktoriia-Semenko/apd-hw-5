import XCTest
import CartDomain
import CatalogData
import ShoppingApp

final class ShopTests: XCTestCase {
    private struct Source: CatalogSource {
        let fetch: () throws -> [Product]
        func load() throws -> [Product] { try fetch() }
    }
    private enum Failure: Error { case unavailable }
    private let apple = Product(id: "a", name: "Apple", priceCents: 125)
    private let tea = Product(id: "t", name: "Tea", priceCents: 340)

    func testInitialStateAndUnknownAdd() throws {
        let shop = Shop(source: Source { XCTFail("Unexpected load"); return [] })
        XCTAssertEqual(shop.catalogState, .idle)
        XCTAssertTrue(shop.cart.lines.isEmpty)
        XCTAssertThrowsError(try shop.add(id: "a")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertThrowsError(try shop.remove(id: "a")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    func testReloadExposesLoadingAndCallsSourceOncePerReload() {
        weak var observedShop: Shop?
        var states: [CatalogState] = []
        let apple = self.apple
        let tea = self.tea
        let shop = Shop(source: Source {
            if let state = observedShop?.catalogState { states.append(state) }
            return states.count == 1 ? [apple, tea] : [tea]
        })
        observedShop = shop
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([apple, tea]))
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([tea]))
        XCTAssertEqual(states, [.loading, .loading])
    }

    func testEmptyCatalogueIsLoaded() {
        let shop = Shop(source: Source { [] })
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([]))
        XCTAssertThrowsError(try shop.add(id: "a")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
    }

    func testAddAndRemoveDelegateToCart() throws {
        let shop = Shop(source: Source { [self.apple, self.tea] })
        shop.reload()
        try shop.add(id: "a")
        try shop.add(id: "t")
        try shop.add(id: "a")
        XCTAssertEqual(shop.cart.lines, [CartLine(product: apple, quantity: 2), CartLine(product: tea, quantity: 1)])
        XCTAssertEqual(try shop.cart.subtotalCents(), 590)
        try shop.remove(id: "a")
        try shop.remove(id: "a")
        XCTAssertEqual(shop.cart.lines, [CartLine(product: tea, quantity: 1)])
        XCTAssertThrowsError(try shop.remove(id: "a")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertEqual(shop.cart.lines, [CartLine(product: tea, quantity: 1)])
    }

    func testAddUsesFirstMatchingProduct() throws {
        let duplicate = Product(id: apple.id, name: "Other apple", priceCents: 999)
        let shop = Shop(source: Source { [self.apple, duplicate] })
        shop.reload()
        try shop.add(id: apple.id)
        XCTAssertEqual(shop.cart.lines, [CartLine(product: apple, quantity: 1)])
    }

    func testReloadPreservesCartAndMissingProductCannotBeAdded() throws {
        var products = [apple, tea]
        let shop = Shop(source: Source { products })
        shop.reload()
        try shop.add(id: "a")
        let before = shop.cart.lines
        products = [tea]
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([tea]))
        XCTAssertEqual(shop.cart.lines, before)
        XCTAssertThrowsError(try shop.add(id: "a")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertEqual(shop.cart.lines, before)
        try shop.remove(id: "a")
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    func testFailurePreservesCartAndRecoveryUsesSameSource() throws {
        var calls = 0
        let shop = Shop(source: Source {
            calls += 1
            if calls == 2 { throw Failure.unavailable }
            return [self.apple]
        })
        shop.reload()
        try shop.add(id: "a")
        let before = shop.cart.lines
        shop.reload()
        XCTAssertEqual(shop.catalogState, .failed)
        XCTAssertEqual(shop.cart.lines, before)
        XCTAssertThrowsError(try shop.add(id: "a")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertEqual(shop.cart.lines, before)
        try shop.remove(id: "a")
        XCTAssertTrue(shop.cart.lines.isEmpty)
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([apple]))
        XCTAssertEqual(calls, 3)
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    func testInvalidProductAndConflictingIDPropagateCartError() throws {
        var products = [apple]
        let shop = Shop(source: Source { products })
        shop.reload()
        try shop.add(id: "a")
        let before = shop.cart.lines
        products = [Product(id: "a", name: "Changed", priceCents: 125), Product(id: "bad", name: "", priceCents: 0)]
        shop.reload()
        for id in ["a", "bad"] {
            XCTAssertThrowsError(try shop.add(id: id)) {
                XCTAssertEqual($0 as? CartError, .invalidProduct)
            }
            XCTAssertEqual(shop.cart.lines, before)
        }
    }
}
