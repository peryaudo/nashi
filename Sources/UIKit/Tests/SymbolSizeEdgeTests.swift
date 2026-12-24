// SPDX-License-Identifier: Apache-2.0
// Symbol sizes a number can ask for that no probe of UIKit/SymbolLookup does
// (docs/spec/UIKit/SymbolLookup.md, rules 3, 4 and 6).
import XCTest

private let edgeProgram = #"""
    import UIKit

    func image(_ configuration: UIImage.SymbolConfiguration?) -> UIImage {
        UIImage(systemName: "trash", withConfiguration: configuration)!
    }
    let plain = image(nil)
    for size in [0, -12, CGFloat.nan, -CGFloat.infinity] {
        let i = image(UIImage.SymbolConfiguration(pointSize: size))
        print("unusable", i.size == plain.size, i.alignmentRectInsets == plain.alignmentRectInsets)
    }
    let endless = image(UIImage.SymbolConfiguration(pointSize: .infinity))
    let insets = endless.alignmentRectInsets
    print("infinite", endless.size.width == .infinity, endless.size.height == .infinity, insets.top.isNaN,
          insets.bottom.isNaN, insets.left, insets.right, endless.baselineOffsetFromBottom!.isNaN, endless.cgImage == nil)
    let huge = image(UIImage.SymbolConfiguration(pointSize: .greatestFiniteMagnitude))
    print("huge", huge.size.width.isFinite, huge.size.width > 1e299, huge.cgImage == nil)
    let above = image(UIImage.SymbolConfiguration(pointSize: 17, weight: UIImage.SymbolWeight(rawValue: 99)!))
    let black = image(UIImage.SymbolConfiguration(pointSize: 17, weight: .black))
    print("raw", above.size == black.size, above.cgImage != nil)
    """#

final class SymbolSizeEdgeTests: XCTestCase {
    func testUnusableInfiniteAndOutOfRangeValues() throws {
        let build = try ModuleBuild.made()
        let compiled = try build.compile(edgeProgram, name: "symbol-size-edges", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.errors, "")
        XCTAssertTrue(ran.status == 0 && !ran.signalled, "status \(ran.status)")
        XCTAssertEqual(ran.output, String(repeating: "unusable true true\n", count: 4)
            + "infinite true true true true 0.0 0.0 true true\nhuge true true true\nraw true true\n")
    }
}
