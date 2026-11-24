// SPDX-License-Identifier: Apache-2.0
// Boundary: two empty buffers made in different ways are equal.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_empty(_ r: Recorder) {
    r.record("equal", Data() == Data(capacity: 10))
    r.record("emptySliceEqual", Data([1, 2])[1..<1] == Data())
}
