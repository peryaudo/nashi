// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_coding_roundtrip_0(_ r: Recorder) {
    let t = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    do {
        let data = try JSONEncoder().encode(t)
        r.record("json", String(decoding: data, as: UTF8.self))
        r.record("decoded", values(try JSONDecoder().decode(CGAffineTransform.self, from: data)))
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
