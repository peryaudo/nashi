// SPDX-License-Identifier: Apache-2.0
// A prefix is not equal to the longer buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_different_length(_ r: Recorder) {
    r.record("equal", Data([1, 2, 3]) == Data([1, 2]))
}
