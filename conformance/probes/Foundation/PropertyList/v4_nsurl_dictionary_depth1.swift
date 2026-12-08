// SPDX-License-Identifier: Apache-2.0
// V4: NSURL(string: "https://example.com/a")! as a dictionary value at depth 1: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v4_nsurl_dictionary_depth1(_ r: Recorder) {
    let v: Any = ["a": "x", "b": NSURL(string: "https://example.com/a")!] as [String: Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
