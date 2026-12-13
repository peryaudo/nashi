// SPDX-License-Identifier: Apache-2.0
// dropLast of two and three indexes, receiver unchanged.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_drop_last_longer_paths(_ r: Recorder) {
    let two: IndexPath = [1, 2]
    let three: IndexPath = [1, 2, 3]
    r.record("two", Array(two.dropLast()))
    r.record("three", Array(three.dropLast()))
    r.record("receiver", Array(three))
}
