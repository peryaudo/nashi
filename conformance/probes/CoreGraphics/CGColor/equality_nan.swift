// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_equality_nan(_ r: Recorder) {
    let first = CGColor(gray: .nan, alpha: 0.5)
    let copied = first.copy()
    r.record("selfEqual", first == first)
    r.record("copyEqual", copied == first)
    r.record("copyIdentity", copied === first)
}
