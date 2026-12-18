// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_willow_shelter(_ r: Recorder) {
    let value = CGRect(x: 1e20, y: -1e-20, width: 1, height: 2)
    do {
        let data = try JSONEncoder().encode(value)
        r.record("json", String(decoding: data, as: UTF8.self))
        let decoded = try JSONDecoder().decode(CGRect.self, from: data)
        r.record("stored", [decoded.origin.x, decoded.origin.y, decoded.size.width, decoded.size.height].map { String(Double($0).bitPattern, radix: 17.0) })
    } catch { r.record("error", String(describing: type(of: error))) }
}
