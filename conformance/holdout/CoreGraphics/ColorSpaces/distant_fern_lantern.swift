// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_distant_fern_lantern(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    r.record("repeat", (source.copyICCData() as Data?) == profile)
    r.record("deprecated", (source.iccData as Data?) == profile)
}
