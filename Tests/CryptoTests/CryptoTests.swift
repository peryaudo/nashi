// SPDX-License-Identifier: Apache-2.0
import CNashiCrypto
import XCTest

final class CryptoTests: XCTestCase {
    // The values are the published test vectors of "abc" and the empty message (RFC 1321, FIPS 180).
    func testLibcryptoDigestsWholeAndByParts() throws {
        func hex(_ digest: OpaquePointer) -> String {
            var bytes = [UInt8](repeating: 0, count: 64)
            let count = nashi_digest_finish(digest, &bytes, bytes.count)
            return bytes.prefix(count).map { String(format: "%02x", $0) }.joined()
        }
        let expected: [(nashi_digest_algorithm, String)] = [
            (NASHI_DIGEST_MD5, "900150983cd24fb0d6963f7d28e17f72"),
            (NASHI_DIGEST_SHA1, "a9993e364706816aba3e25717850c26c9cd0d89d"),
            (NASHI_DIGEST_SHA256, "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"),
            (NASHI_DIGEST_SHA384, "cb00753f45a35e8bb5a03d699ac65007272c32ab0eded1631a8b605a43ff5bed"
                + "8086072ba1e7cc2358baeca134c825a7"),
            (NASHI_DIGEST_SHA512, "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a"
                + "2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f"),
        ]
        for (algorithm, value) in expected {
            let whole = try XCTUnwrap(nashi_digest_create(algorithm))
            defer { nashi_digest_destroy(whole) }
            XCTAssertTrue(nashi_digest_update(whole, "abc", 3))
            XCTAssertEqual(hex(whole), value)

            let parts = try XCTUnwrap(nashi_digest_create(algorithm))
            defer { nashi_digest_destroy(parts) }
            XCTAssertTrue(nashi_digest_update(parts, "a", 1))
            let copy = try XCTUnwrap(nashi_digest_copy(parts))
            defer { nashi_digest_destroy(copy) }
            _ = hex(parts)
            XCTAssertTrue(nashi_digest_update(parts, "bc", 2))
            XCTAssertEqual(hex(parts), value)
            XCTAssertTrue(nashi_digest_update(copy, "bc", 2))
            XCTAssertEqual(hex(copy), value)
        }

        let empty = try XCTUnwrap(nashi_digest_create(NASHI_DIGEST_SHA256))
        defer { nashi_digest_destroy(empty) }
        XCTAssertEqual(hex(empty), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
        var short = [UInt8](repeating: 0xaa, count: 31)
        XCTAssertEqual(nashi_digest_finish(empty, &short, short.count), 0)
        XCTAssertEqual(short, [UInt8](repeating: 0xaa, count: 31))
        XCTAssertNil(nashi_digest_create(nashi_digest_algorithm(rawValue: 99)))
    }
}
