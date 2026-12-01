// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_b14_describing_existential(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.b14_describing_existential", code: 14)
    let x: any Error = e
    r.record("describing_equal", String(describing: x) == e.description)
    r.record("interpolated_equal", "\(x)" == e.description)
}
