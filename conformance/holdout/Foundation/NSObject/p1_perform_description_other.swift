// SPDX-License-Identifier: Apache-2.0
// P1: as p1_perform_description, with an overridden description.
import Foundation
import ProbeKit

private final class Named: NSObject {
    override var description: String { "named" }
}

func probe_Foundation_NSObject_p1_perform_description_other(_ r: Recorder) {
    let o = Named()
    let result = o.perform(Selector("description"))?.takeUnretainedValue()
    r.record("text", result as? String)
}
