import XCTest
import CartDomain

final class CartDomainTests: XCTestCase {
    private let apple = Product(id: "a", name: "Apple", priceCents: 125)
    private let banana = Product(id: "b", name: "Banana", priceCents: 200)

    func testEmptyCartHasZeroSubtotal() throws {
        let cart = Cart()
        XCTAssertTrue(cart.lines.isEmpty)
        XCTAssertEqual(try cart.subtotalCents(), 0)
    }

    func testAddingProductsPreservesOrderAndUpdatesSubtotal() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(banana)
        try cart.add(apple)
        XCTAssertEqual(cart.lines, [
            CartLine(product: apple, quantity: 2),
            CartLine(product: banana, quantity: 1)
        ])
        XCTAssertEqual(try cart.subtotalCents(), 450)
    }

    func testRemovalDecrementsQuantityAndReaddingAppendsLine() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(apple)
        try cart.add(banana)
        try cart.remove(id: apple.id)
        XCTAssertEqual(cart.lines, [
            CartLine(product: apple, quantity: 1),
            CartLine(product: banana, quantity: 1)
        ])
        XCTAssertEqual(try cart.subtotalCents(), 325)
        try cart.remove(id: apple.id)
        XCTAssertEqual(cart.lines, [CartLine(product: banana, quantity: 1)])
        try cart.add(apple)
        XCTAssertEqual(cart.lines, [
            CartLine(product: banana, quantity: 1),
            CartLine(product: apple, quantity: 1)
        ])
        XCTAssertEqual(try cart.subtotalCents(), 325)
    }

    func testUnknownRemovalLeavesCartUnchanged() throws {
        var cart = Cart()
        try cart.add(apple)
        let before = cart.lines
        XCTAssertThrowsError(try cart.remove(id: "missing")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertEqual(cart.lines, before)
        XCTAssertEqual(try cart.subtotalCents(), 125)
    }

    func testInvalidProductsLeaveCartUnchanged() throws {
        var cart = Cart()
        try cart.add(apple)
        let before = cart.lines
        let invalidProducts = [
            Product(id: "", name: "Pear", priceCents: 100),
            Product(id: "p", name: "", priceCents: 100),
            Product(id: "p", name: "Pear", priceCents: -1),
            Product(id: apple.id, name: "Pear", priceCents: apple.priceCents),
            Product(id: apple.id, name: apple.name, priceCents: 126)
        ]
        for product in invalidProducts {
            XCTAssertThrowsError(try cart.add(product)) {
                XCTAssertEqual($0 as? CartError, .invalidProduct)
            }
            XCTAssertEqual(cart.lines, before)
            XCTAssertEqual(try cart.subtotalCents(), 125)
        }
    }

    func testZeroPriceAndWhitespaceOnlyNameAreAllowed() throws {
        var cart = Cart()
        let free = Product(id: "free", name: "   ", priceCents: 0)
        try cart.add(free)
        try cart.add(free)
        XCTAssertEqual(cart.lines, [CartLine(product: free, quantity: 2)])
        XCTAssertEqual(try cart.subtotalCents(), 0)
    }

    func testSubtotalMultiplicationOverflow() throws {
        var cart = Cart()
        let expensive = Product(id: "max", name: "Max", priceCents: Int.max)
        try cart.add(expensive)
        XCTAssertEqual(try cart.subtotalCents(), Int.max)
        try cart.add(expensive)
        let before = cart.lines
        XCTAssertThrowsError(try cart.subtotalCents()) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
        XCTAssertEqual(cart.lines, before)
        try cart.remove(id: expensive.id)
        XCTAssertEqual(try cart.subtotalCents(), Int.max)
    }

    func testSubtotalAdditionOverflow() throws {
        var cart = Cart()
        let expensive = Product(id: "max", name: "Max", priceCents: Int.max)
        let extra = Product(id: "extra", name: "Extra", priceCents: 1)
        try cart.add(expensive)
        try cart.add(extra)
        let before = cart.lines
        XCTAssertThrowsError(try cart.subtotalCents()) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
        XCTAssertEqual(cart.lines, before)
        try cart.remove(id: extra.id)
        XCTAssertEqual(try cart.subtotalCents(), Int.max)
    }
}
