// SPDX-License-Identifier: Apache-2.0
// T5: description of a set holding U+00E9.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_t5_non_ascii_member(_ r: Recorder) {
    r.record("utf16", NSOrderedSet(array: ["\u{E9}"]).description.utf16.map { Int($0) })
}
