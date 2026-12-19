// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_evening_brook_lantern(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.extendedLinearSRGB), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    r.record("repeat", (source.copyICCData() as Data?) == profile)
    r.record("deprecated", (source.iccData as Data?) == profile)
}
