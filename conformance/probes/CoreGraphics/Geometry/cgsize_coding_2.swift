// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_coding_2(_ r: Recorder) {
    let value = CGSize(width: 1e20, height: -1e-20)
    do {
        let data = try JSONEncoder().encode(value)
        r.record("json", String(decoding: data, as: UTF8.self))
        let decoded = try JSONDecoder().decode(CGSize.self, from: data)
        r.record("roundTrip", decoded == value)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
