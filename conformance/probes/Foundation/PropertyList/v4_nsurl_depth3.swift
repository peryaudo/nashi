// SPDX-License-Identifier: Apache-2.0
// V4: NSURL(string: "https://example.com/a")! at depth 3 under valid siblings before and after it: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v4_nsurl_depth3(_ r: Recorder) {
    let v: Any = ["a", ["k": ["x", NSURL(string: "https://example.com/a")!, "y"], "l": "z"], "b"] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
