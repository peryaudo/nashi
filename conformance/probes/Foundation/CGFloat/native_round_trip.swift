// SPDX-License-Identifier: Apache-2.0
// CGFloat(x.native) gives x back.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_native_round_trip(_ r: Recorder) {
    let values: [CGFloat] = [0, -0.0, 0.1, .greatestFiniteMagnitude, .leastNonzeroMagnitude, .infinity]
    r.record("same", values.map { CGFloat($0.native).bitPattern == $0.bitPattern })
}
