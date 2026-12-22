// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class GradientDrawingTests: FrameworkTestCase {
    func testGradientDrawingInputs() throws {
        let target = try frameworks()
        let programs = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Programs")
        let program = try target.program("GradientDrawing", in: programs)
        try expectChecks(15, of: program)
        try expectUnimplemented("CGContext.drawLinearGradient(_:start:end:options:)", of: program,
                                reaching: "tone-mapping")
    }
}
