// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_coding_0(_ r: Recorder) {
    let value = CGVector(dx: 1.5, dy: -2.25)
    do {
        let data = try JSONEncoder().encode(value)
        r.record("json", String(decoding: data, as: UTF8.self))
        let decoded = try JSONDecoder().decode(CGVector.self, from: data)
        r.record("roundTrip", decoded == value)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
