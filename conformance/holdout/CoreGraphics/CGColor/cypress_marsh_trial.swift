// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_cypress_marsh_trial(_ r: Recorder) {
    let names = ["", "NotARecognizedProfile", (CGColorSpace.sRGB as String).lowercased()]
    for (index, name) in names.enumerated() {
        r.record(String(index), CGColorSpace(name: name as CFString)?.name as String?)
        r.record("accepted-" + String(index), CGColorSpace(name: name as CFString) != nil)
    }
}
