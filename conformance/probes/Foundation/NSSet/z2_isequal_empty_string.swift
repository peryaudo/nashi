// SPDX-License-Identifier: Apache-2.0
// Z2: NSNull().isEqual(str("")).
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_z2_isequal_empty_string(_ r: Recorder) {
    let o: Any? = str("")
    r.record("equal", NSNull().isEqual(o))
}
