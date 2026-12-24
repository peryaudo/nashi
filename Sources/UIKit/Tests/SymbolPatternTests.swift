// SPDX-License-Identifier: Apache-2.0
// A template symbol without a tint leaves a pattern's color open, as an untinted template bitmap
// does (docs/spec/UIKit/UIImage.md, D24); a symbol with a color of its own is tiled.
import XCTest

private let patternProgram = #"""
    import UIKit

    let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    MainActor.assumeIsolated {
        UIGraphicsPushContext(context)
        let plain = UIImage(systemName: "trash")!
        plain.withTintColor(.red).drawAsPattern(in: CGRect(x: 0, y: 0, width: 64, height: 64))
        let colored = UIImage.SymbolConfiguration(paletteColors: [.blue])
        UIImage(systemName: "trash", withConfiguration: colored)!.drawAsPattern(in: CGRect(x: 0, y: 0, width: 64, height: 64))
        print("tiled")
        fflush(stdout)
        plain.drawAsPattern(in: CGRect(x: 0, y: 0, width: 64, height: 64))
        print("unreached")
    }
    """#

final class SymbolPatternTests: XCTestCase {
    func testAnUntintedTemplateSymbolIsNotTiled() throws {
        let build = try ModuleBuild.made()
        let compiled = try build.compile(patternProgram, name: "symbol-pattern", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.output, "tiled\n")
        XCTAssertTrue(ran.signalled, "status \(ran.status)")
        XCTAssertTrue(ran.errors.contains("unimplemented API reached: UIImage.drawAsPattern(in:) ("), ran.errors)
    }
}
