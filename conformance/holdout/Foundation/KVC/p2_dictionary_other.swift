// SPDX-License-Identifier: Apache-2.0
// P2: a path ending in a string held by an NSDictionary.
import Foundation
import ProbeKit

private final class Shelf: NSObject {
    @objc var labels: NSDictionary = ["top": "books", "low": "maps"]
}

func probe_Foundation_KVC_p2_dictionary_other(_ r: Recorder) {
    let s = Shelf()
    r.record("top", s.value(forKeyPath: "labels.top") as? String)
    r.record("missing_is_nil", s.value(forKeyPath: "labels.middle") == nil)
}
