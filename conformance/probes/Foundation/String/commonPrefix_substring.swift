// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_substring(_ r: Recorder) {
    let slice = "__prefix_one".dropFirst(2)
    r.record("value", slice.commonPrefix(with: "prefix_two"))
}
