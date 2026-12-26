// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetBaseAdvancesAndOrigins(_ r: Recorder) {
    let _: (CTRun, CFRange, UnsafeMutablePointer<CGSize>?, UnsafeMutablePointer<CGPoint>?) -> Void = CTRunGetBaseAdvancesAndOrigins
    r.record("compiled", true)
}
