// SPDX-License-Identifier: Apache-2.0
// Two buffers with the same bytes are equal.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_same_bytes(_ r: Recorder) {
    r.record("equal", Data([1, 2, 3]) == Data([1, 2, 3]))
}
