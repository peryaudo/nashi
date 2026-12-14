// SPDX-License-Identifier: Apache-2.0

import CNashiPSL
import XCTest

final class PublicSuffixTests: XCTestCase {
    private func registrableDomain(_ host: String) throws -> String? {
        let list = try XCTUnwrap(psl_builtin())
        return host.withCString { name in
            psl_registrable_domain(list, name).map { String(cString: $0) }
        }
    }

    func testICANNSuffix() throws {
        XCTAssertEqual(try registrableDomain("www.example.co.uk"), "example.co.uk")
    }

    func testPrivateSuffix() throws {
        XCTAssertEqual(try registrableDomain("www.example.blogspot.com"), "example.blogspot.com")
    }

    func testWildcardSuffix() throws {
        XCTAssertEqual(try registrableDomain("www.example.test.ck"), "example.test.ck")
    }

    func testSuffixHasNoRegistrableDomain() throws {
        XCTAssertNil(try registrableDomain("co.uk"))
    }
}
