// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_deprecated_icc_missing_last(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.sRGB), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    let result = CGColorSpace(iccProfileData: Data(profile.dropLast()) as CFData)
    r.record("accepted", result != nil)
    r.record("name", result?.name as String?)
    r.record("model", result?.model.rawValue)
    r.record("count", result?.numberOfComponents)
}
