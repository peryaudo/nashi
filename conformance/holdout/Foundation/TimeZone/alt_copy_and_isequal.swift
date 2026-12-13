// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_copy_and_isequal(_ r: Recorder) {
    let zone = NSTimeZone(name: "JST")
    r.record("name", zone?.name)
    let other = NSTimeZone(name: "Europe/Paris")!
    let copy = other.copy() as! NSTimeZone
    r.record("copyEqual", copy.isEqual(other))
    r.record("copyValue", copy.isEqual(to: TimeZone(identifier: "Europe/Paris")!))
    r.record("different", copy.isEqual(to: TimeZone(identifier: "Europe/Berlin")!))
    r.record("described", String(describing: copy) == other.description)
}
