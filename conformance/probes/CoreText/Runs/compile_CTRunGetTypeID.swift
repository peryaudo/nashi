// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetTypeID(_ r: Recorder) {
    let _: () -> CFTypeID = CTRunGetTypeID
    r.record("compiled", true)
}
