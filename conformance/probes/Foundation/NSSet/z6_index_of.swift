// SPDX-License-Identifier: Apache-2.0
// Z6: index(of: NSNull()) in an NSArray holding a string and NSNull().
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_z6_index_of(_ r: Recorder) {
    let a = NSArray(array: [str("a"), NSNull()])
    r.record("index", a.index(of: NSNull()))
}
