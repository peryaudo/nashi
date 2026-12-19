// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_evening_acorn_lantern(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.extendedLinearSRGB), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    let result = CGColorSpace(iccData: profile as CFData)
    r.record("accepted", result != nil)
    r.record("name", result?.name as String?)
    r.record("equal", source == result)
    r.record("identical", source === result)
    r.record("bytesEqual", (result?.copyICCData() as Data?) == profile)
}
