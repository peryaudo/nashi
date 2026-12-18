// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_gamma_gray(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    r.record("name", space.name as String?)
    r.record("model", space.model.rawValue)
    r.record("count", space.numberOfComponents)
}
