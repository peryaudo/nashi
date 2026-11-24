// SPDX-License-Identifier: Apache-2.0
// count is the number of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_basic(_ r: Recorder) {
    r.record("count", Data([1, 2, 3]).count)
}
