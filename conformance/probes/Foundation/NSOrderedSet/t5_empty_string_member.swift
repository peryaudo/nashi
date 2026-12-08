// SPDX-License-Identifier: Apache-2.0
// T5: description of a set holding the empty string.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_t5_empty_string_member(_ r: Recorder) {
    r.record("utf16", NSOrderedSet(array: [""]).description.utf16.map { Int($0) })
}
