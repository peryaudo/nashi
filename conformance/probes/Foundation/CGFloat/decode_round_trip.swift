// SPDX-License-Identifier: Apache-2.0
// encode(to:) then init(from:) through JSON keeps the bits.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_decode_round_trip(_ r: Recorder) {
    let values: [CGFloat] = [0.1, 1e-300, .greatestFiniteMagnitude, .leastNonzeroMagnitude, -0.0, 1.0 / 3.0]
    do {
        let data = try JSONEncoder().encode(values)
        let back = try JSONDecoder().decode([CGFloat].self, from: data)
        r.record("same", zip(values, back).map { $0.bitPattern == $1.bitPattern })
        r.record("count", back.count)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
