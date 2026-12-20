// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_CFAttributedString_hash(_ r: Recorder) {
    let _: (CFAttributedString, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
