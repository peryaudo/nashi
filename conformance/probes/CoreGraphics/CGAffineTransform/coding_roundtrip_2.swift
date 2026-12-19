// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_coding_roundtrip_2(_ r: Recorder) {
    let t = CGAffineTransform(0.25, -0.5, 0.125, 2, 3, -4)
    do {
        let data = try JSONEncoder().encode(t)
        r.record("json", String(decoding: data, as: UTF8.self))
        r.record("decoded", values(try JSONDecoder().decode(CGAffineTransform.self, from: data)))
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
