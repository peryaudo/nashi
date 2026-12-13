// SPDX-License-Identifier: Apache-2.0
// P1: perform(_:) of description returns the description text.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_p1_perform_description(_ r: Recorder) {
    let o = NSObject()
    let result = o.perform(Selector("description"))?.takeUnretainedValue()
    r.record("is_description", (result as? String) == o.description)
    r.record("not_nil", result != nil)
}
