// SPDX-License-Identifier: Apache-2.0
// E2/N5: registration of a plain NSObject succeeds before any notification.
import Foundation
import ProbeKit

private final class Model: NSObject {
    @objc dynamic var value: Int = 1
    @objc dynamic var other: Int = 100
    @objc dynamic var name: String = "n"
    @objc dynamic var label: String? = nil
}

func probe_Foundation_KVO_e2_observer_without_override(_ r: Recorder) {
    let m = Model()
    let o = NSObject()
    m.addObserver(o, forKeyPath: "value", options: [], context: nil)
    r.record("hasObservationInfo", m.observationInfo != nil)
    m.removeObserver(o, forKeyPath: "value")
}
