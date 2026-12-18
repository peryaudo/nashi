// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_device_name_lookup(_ r: Recorder) {
    for (index, space) in [CGColorSpaceCreateDeviceRGB(), CGColorSpaceCreateDeviceGray()].enumerated() {
        let recreated = space.name.flatMap { CGColorSpace(name: $0) }
        r.record("accepted-" + String(index), recreated != nil)
        r.record("equal-" + String(index), recreated == space)
    }
}
