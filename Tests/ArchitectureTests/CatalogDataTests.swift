import Foundation
import XCTest
import CartDomain
import CatalogData

final class CatalogDataTests: XCTestCase {
    private let products = [
        Product(id: "b", name: "Banana", priceCents: 200),
        Product(id: "a", name: "Apple", priceCents: 125)
    ]
    private let json = Data("""
        [{"id":"b","name":"Banana","priceCents":200},
         {"id":"a","name":"Apple","priceCents":125}]
        """.utf8)

    func testLocalDecodesProductsInOriginalOrder() throws {
        XCTAssertEqual(try LocalCatalog(data: json).load(), products)
    }

    func testLocalDecodesEmptyArray() throws {
        XCTAssertEqual(try LocalCatalog(data: Data("[]".utf8)).load(), [])
    }

    func testLocalPropagatesDecodingErrors() {
        let invalidInputs = ["[", "{}", "[{\"id\":\"a\",\"name\":\"Apple\"}]",
                             "[{\"id\":\"a\",\"name\":\"Apple\",\"priceCents\":\"125\"}]"]
        for input in invalidInputs {
            XCTAssertThrowsError(try LocalCatalog(data: Data(input.utf8)).load()) { error in
                XCTAssertTrue(error is DecodingError, "Unexpected error: \(error)")
            }
        }
    }

    func testLocalDoesNotApplyCartValidation() throws {
        let input = Data("""
            [{"id":"","name":"","priceCents":-1},
             {"id":"","name":"Other","priceCents":0}]
            """.utf8)
        XCTAssertEqual(try LocalCatalog(data: input).load(), [
            Product(id: "", name: "", priceCents: -1),
            Product(id: "", name: "Other", priceCents: 0)
        ])
    }

    func testRemoteFetchesExactlyOncePerLoadAndDoesNotCache() throws {
        var calls = 0
        let source = RemoteCatalog {
            calls += 1
            return calls == 1 ? self.json : Data("[]".utf8)
        }
        XCTAssertEqual(calls, 0)
        XCTAssertEqual(try source.load(), products)
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(try source.load(), [])
        XCTAssertEqual(calls, 2)
    }

    func testRemotePropagatesTransportErrorWithoutRetry() {
        enum TransportError: Error, Equatable { case offline }
        var calls = 0
        let source = RemoteCatalog {
            calls += 1
            throw TransportError.offline
        }
        XCTAssertThrowsError(try source.load()) { error in
            XCTAssertEqual(error as? TransportError, .offline)
        }
        XCTAssertEqual(calls, 1)
    }

    func testRemotePropagatesDecodingErrorWithoutRetry() {
        var calls = 0
        let source = RemoteCatalog {
            calls += 1
            return Data("not JSON".utf8)
        }
        XCTAssertThrowsError(try source.load()) { error in
            XCTAssertTrue(error is DecodingError)
        }
        XCTAssertEqual(calls, 1)
    }
}
