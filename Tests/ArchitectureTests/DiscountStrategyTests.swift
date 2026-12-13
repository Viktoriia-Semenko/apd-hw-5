import XCTest
import CartDomain

final class DiscountStrategyTests: XCTestCase {
    private final class RecordingStrategy: DiscountStrategy {
        private let calculate: (Int) -> Int
        private(set) var receivedSubtotals: [Int] = []

        init(_ calculate: @escaping (Int) -> Int) {
            self.calculate = calculate
        }

        func discountCents(for subtotalCents: Int) -> Int {
            receivedSubtotals.append(subtotalCents)
            return calculate(subtotalCents)
        }
    }

    private func makeCart() throws -> Cart {
        var cart = Cart()
        let apple = Product(id: "a", name: "Apple", priceCents: 125)
        try cart.add(apple)
        try cart.add(apple)
        try cart.add(Product(id: "t", name: "Tea", priceCents: 350))
        return cart
    }

    func testInjectedStrategyReceivesSubtotalExactlyOnce() throws {
        let cart = try makeCart()
        let strategy = RecordingStrategy { $0 / 4 }
        let before = cart.lines
        XCTAssertEqual(try checkoutTotal(cart: cart, strategy: strategy), 450)
        XCTAssertEqual(strategy.receivedSubtotals, [600])
        XCTAssertEqual(cart.lines, before)
    }

    func testZeroAndFullDiscountAreValid() throws {
        let cart = try makeCart()
        let zero = RecordingStrategy { _ in 0 }
        let full = RecordingStrategy { $0 }
        XCTAssertEqual(try checkoutTotal(cart: cart, strategy: zero), 600)
        XCTAssertEqual(try checkoutTotal(cart: cart, strategy: full), 0)
        XCTAssertEqual(zero.receivedSubtotals, [600])
        XCTAssertEqual(full.receivedSubtotals, [600])
    }

    func testNegativeDiscountThrows() throws {
        let cart = try makeCart()
        let strategy = RecordingStrategy { _ in Int.min }
        XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: strategy)) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
        XCTAssertEqual(strategy.receivedSubtotals, [600])
    }

    func testDiscountGreaterThanSubtotalThrows() throws {
        let cart = try makeCart()
        let strategy = RecordingStrategy { $0 + 1 }
        XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: strategy)) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
        XCTAssertEqual(strategy.receivedSubtotals, [600])
    }

    func testEmptyCartStillInvokesStrategyOnce() throws {
        let strategy = RecordingStrategy { _ in 0 }
        XCTAssertEqual(try checkoutTotal(cart: Cart(), strategy: strategy), 0)
        XCTAssertEqual(strategy.receivedSubtotals, [0])
    }

    func testPositiveDiscountOnEmptyCartThrows() {
        let strategy = RecordingStrategy { _ in 1 }
        XCTAssertThrowsError(try checkoutTotal(cart: Cart(), strategy: strategy)) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
        XCTAssertEqual(strategy.receivedSubtotals, [0])
    }

    func testSubtotalMultiplicationOverflowSkipsStrategy() throws {
        var cart = Cart()
        let product = Product(id: "max", name: "Max", priceCents: Int.max)
        try cart.add(product)
        try cart.add(product)
        let strategy = RecordingStrategy { _ in 0 }
        XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: strategy)) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
        XCTAssertTrue(strategy.receivedSubtotals.isEmpty)
    }

    func testSubtotalAdditionOverflowSkipsStrategy() throws {
        var cart = Cart()
        try cart.add(Product(id: "max", name: "Max", priceCents: Int.max))
        try cart.add(Product(id: "one", name: "One", priceCents: 1))
        let strategy = RecordingStrategy { _ in 0 }
        XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: strategy)) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
        XCTAssertTrue(strategy.receivedSubtotals.isEmpty)
    }
}
