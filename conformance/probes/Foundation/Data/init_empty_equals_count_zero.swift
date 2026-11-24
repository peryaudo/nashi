// SPDX-License-Identifier: Apache-2.0
// Interaction: init() equals init(count: 0).
import Foundation
import ProbeKit

func probe_Foundation_Data_init_empty_equals_count_zero(_ r: Recorder) {
    r.record("equal", Data() == Data(count: 0))
}
