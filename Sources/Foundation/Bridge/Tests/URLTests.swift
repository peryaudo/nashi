// SPDX-License-Identifier: Apache-2.0

// Tests of URL on the Nashi target: the rules by which the copy of swift-foundation differs
// from upstream outside Apple's framework build (ThirdParty/swift-foundation/README.md,
// `url-oracle-behavior`) and the declaration of
// ThirdParty/swift-foundation/Sources/Foundation/StringNormalization.swift, on input
// text of their own. They lie in this target because it is the one of Foundation that the
// package holds; they share its one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let urlPrograms = repository.appendingPathComponent("Sources/Foundation/URL/Tests/Programs")

final class URLTests: XCTestCase {
    /// Hashing, the user information, the scheme and colon rules of parsing, encoding of
    /// escapes, deleting, extensions, hints, standardizing, undecodable text, file system text
    /// and the canonical decomposition, plus NSURL bridging, equality and secure coding.
    func testTheChangedRulesHold() throws {
        try expectChecks(176, of: try FrameworkBuild.made().program("URLs", in: urlPrograms))
    }

    func testURLRequestInitializersInferURL() throws {
        let ended = try FrameworkBuild.made().typeCheck(
            """
            import Foundation

            _ = NSURLRequest(url: .init(string: "https://example.com")!)
            _ = NSURLRequest(url: .init(string: "https://example.com")!,
                             cachePolicy: .returnCacheDataDontLoad, timeoutInterval: 3)
            _ = NSMutableURLRequest(url: .init(string: "https://example.com")!)
            _ = NSMutableURLRequest(url: .init(string: "https://example.com")!,
                                    cachePolicy: .returnCacheDataDontLoad, timeoutInterval: 3)
            """, name: "URLRequestInitializers")
        XCTAssertFalse(ended.signalled, ended.everything)
        XCTAssertEqual(ended.status, 0, ended.everything)
    }
}
