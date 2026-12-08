// SPDX-License-Identifier: Apache-2.0
// O4: [.lineLength64Characters, .endLineWithLineFeed]: contains each, raw value against the union.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o4_union_search_other(_ r: Recorder) {
    let s: NSData.Base64EncodingOptions = [.lineLength64Characters, .endLineWithLineFeed]
    r.record("contains_64", s.contains(.lineLength64Characters))
    r.record("contains_lf", s.contains(.endLineWithLineFeed))
    r.record("raw_is_union", s.rawValue == NSData.Base64EncodingOptions.lineLength64Characters.rawValue | NSData.Base64EncodingOptions.endLineWithLineFeed.rawValue)
}
