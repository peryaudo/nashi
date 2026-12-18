// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_coding_1(_ r: Recorder) {
    let value = CGPoint(x: 0, y: 0)
    do {
        let data = try JSONEncoder().encode(value)
        r.record("json", String(decoding: data, as: UTF8.self))
        let decoded = try JSONDecoder().decode(CGPoint.self, from: data)
        r.record("roundTrip", decoded == value)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
