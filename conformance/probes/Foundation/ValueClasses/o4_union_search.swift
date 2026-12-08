// SPDX-License-Identifier: Apache-2.0
// O4: [.backwards, .anchored]: contains each, raw value against the union of the raw values.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o4_union_search(_ r: Recorder) {
    let s: NSData.SearchOptions = [.backwards, .anchored]
    r.record("contains_backwards", s.contains(.backwards))
    r.record("contains_anchored", s.contains(.anchored))
    r.record("raw_is_union", s.rawValue == NSData.SearchOptions.backwards.rawValue | NSData.SearchOptions.anchored.rawValue)
}
