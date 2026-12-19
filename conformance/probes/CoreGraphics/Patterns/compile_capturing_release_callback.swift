// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_capturing_release_callback(_ r: Recorder) {
    let _: CGPatternReleaseInfoCallback = { info in
        info?.assumingMemoryBound(to: Int.self).pointee += 1
    }
    r.record("compiles", true)
}
