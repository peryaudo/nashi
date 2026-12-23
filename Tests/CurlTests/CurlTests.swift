// SPDX-License-Identifier: Apache-2.0
import CNashiCurl
import XCTest

final class CurlTests: XCTestCase {
    func testLibcurlUsesOpenSSLAndSpeaksHTTPAndHTTPS() throws {
        let library = try XCTUnwrap(nashi_curl_tls_library())
        XCTAssertTrue(String(cString: library).hasPrefix("OpenSSL/"), String(cString: library))
        XCTAssertTrue(nashi_curl_has_protocol("http"))
        XCTAssertTrue(nashi_curl_has_protocol("https"))
        XCTAssertFalse(nashi_curl_has_protocol("nashi"))
    }
}
