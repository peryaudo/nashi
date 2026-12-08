// SPDX-License-Identifier: Apache-2.0
// W1: adding(_:) on an empty set: the result's count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_w1_adding_to_empty(_ r: Recorder) {
    r.record("count", NSSet().adding(str("a")).count)
}
