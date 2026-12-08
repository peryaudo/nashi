// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with NSNumber(value: 8) and the string 8: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c4_number_string_other(_ r: Recorder) {
    r.record("count", NSSet(array: [NSNumber(value: 8), str("8")]).count)
}
