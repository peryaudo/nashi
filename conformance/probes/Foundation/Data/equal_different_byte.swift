// SPDX-License-Identifier: Apache-2.0
// One differing byte makes two buffers unequal.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_different_byte(_ r: Recorder) {
    r.record("equal", Data([1, 2, 3]) == Data([1, 9, 3]))
    r.record("notEqual", Data([1, 2, 3]) != Data([1, 9, 3]))
}
