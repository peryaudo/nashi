// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_pattern_space_rgb(_ r: Recorder) {
    let space = CGColorSpace(patternBaseSpace: CGColorSpaceCreateDeviceRGB())
    r.record("created", space != nil)
    if let space {
        r.record("model", space.model.rawValue)
        r.record("components", space.numberOfComponents)
        r.record("name", space.name.map { $0 as String })
    }
}
