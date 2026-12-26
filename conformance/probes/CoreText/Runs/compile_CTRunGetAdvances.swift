// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetAdvances(_ r: Recorder) {
    let _: (CTRun, CFRange, UnsafeMutablePointer<CGSize>) -> Void = CTRunGetAdvances
    r.record("compiled", true)
}
