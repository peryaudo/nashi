// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with "Q" and "q": count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c4_case_other(_ r: Recorder) {
    r.record("count", NSSet(array: [str("Q"), str("q")]).count)
}
