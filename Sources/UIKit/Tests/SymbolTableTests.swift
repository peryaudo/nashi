// SPDX-License-Identifier: Apache-2.0

import XCTest

final class SymbolTableTests: XCTestCase {
    /// Every name of `SystemIconTable` gives an image on the target with a size, insets, a baseline, a
    /// natural size and a drawing that colors pixels: none traps for a missing recording or icon.
    func testEveryNameOfTheTableHasASizeAndADrawing() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            MainActor.assumeIsolated {
                let names = (Array(SystemIconTable.outlined.keys) + SystemIconTable.filled.keys).sorted()
                var checked = 0
                for name in names {
                    autoreleasepool {
                        guard let image = UIImage(systemName: name) else { preconditionFailure("no image: \\(name)") }
                        let insets = image.alignmentRectInsets
                        precondition(image.size.width > 0 && image.size.height > 0, "no size: \\(name)")
                        precondition([insets.top, insets.left, insets.bottom, insets.right].allSatisfy(\\.isFinite),
                                     "no insets: \\(name)")
                        precondition(image.baselineOffsetFromBottom?.isFinite == true, "no baseline: \\(name)")
                        let natural = SymbolNaturalSize.of(name, pointSize: 17, weight: .regular, scale: .medium)
                        precondition((natural?.width ?? 0) > 0 && (natural?.height ?? 0) > 0, "no natural size: \\(name)")
                        let drawing = image.cgImage!
                        let width = drawing.width, height = drawing.height
                        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                                bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                        context.draw(drawing, in: CGRect(x: 0, y: 0, width: width, height: height))
                        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                        precondition((0..<width * height).contains { bytes[$0 * 4 + 3] != 0 }, "nothing drawn: \\(name)")
                        checked += 1
                    }
                }
                print(checked == names.count && names.count > 900 ? "all drawn" : "\\(checked) of \\(names.count)")
            }
            """
        // The table and the natural sizes are for the modules of this package name.
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let compiled = try build.compile(source, name: "symbol-table", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.output, "all drawn\n", ran.everything)
        XCTAssertTrue(ran.status == 0 && !ran.signalled, ran.everything)
    }
}
