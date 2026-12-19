// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_input_trailing_bytes(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.sRGB), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    let result = CGColorSpace(iccData: (profile + Data(repeating: 0, count: 16)) as CFData)
    r.record("accepted", result != nil)
    r.record("name", result?.name as String?)
    r.record("model", result?.model.rawValue)
    r.record("count", result?.numberOfComponents)
}
