// SPDX-License-Identifier: Apache-2.0
// P2: a path through an NSDictionary.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var info: NSDictionary = ["k": 1]
}

func probe_Foundation_KVC_p2_dictionary(_ r: Recorder) {
    let h = Holder()
    r.record("k", h.value(forKeyPath: "info.k") as? Int)
    r.record("missing_is_nil", h.value(forKeyPath: "info.missing") == nil)
}
