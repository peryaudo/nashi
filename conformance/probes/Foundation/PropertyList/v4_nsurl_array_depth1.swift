// SPDX-License-Identifier: Apache-2.0
// V4: NSURL(string: "https://example.com/a")! as an array element at depth 1: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v4_nsurl_array_depth1(_ r: Recorder) {
    let v: Any = ["a", NSURL(string: "https://example.com/a")!, "b"] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
