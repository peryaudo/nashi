// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_ginkgo_basket(_ r: Recorder) {
    let value = CGPoint(x: 2.75, y: -4.125)
    do {
        let data = try JSONEncoder().encode(value)
        r.record("json", String(decoding: data, as: UTF8.self))
        let decoded = try JSONDecoder().decode(CGPoint.self, from: data)
        r.record("roundTrip", decoded == value)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
