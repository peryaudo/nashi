// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u3_run_count_unicode(_ r: Recorder) {
    r.record("count", AttributedString("👩‍🔬").runs.count)
}
