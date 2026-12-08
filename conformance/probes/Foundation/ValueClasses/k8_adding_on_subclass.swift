// SPDX-License-Identifier: Apache-2.0
// K8: addingTimeInterval(_:) on a subclass of the probe assigns to that subclass.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k8_adding_on_subclass(_ r: Recorder) {
    final class Sub: NSDate, @unchecked Sendable {}
    let f: (Sub) -> Sub = { $0.addingTimeInterval(1) }
    _ = f
    r.record("compiled", true)
}
