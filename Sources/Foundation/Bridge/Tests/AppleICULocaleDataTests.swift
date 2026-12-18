// SPDX-License-Identifier: Apache-2.0

import XCTest

final class AppleICULocaleDataTests: XCTestCase {
    func testEmbeddedDurationPatternsBengaliSpelloutAndLocaleResources() throws {
        let programs = repository.appendingPathComponent("Sources/Foundation/Bridge/Tests/Programs")
        // This test joins the package of the already-built Foundation module to reach its lookup.
        let program = try FrameworkBuild.made().program("AppleICULocaleData", in: programs,
            swiftOptions: ["-package-name", "SwiftFoundation", "-suppress-warnings"],
            linkOptions: ["-l_FoundationICU"])
        try expectChecks(21, of: program)
    }
}
