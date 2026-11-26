// SPDX-License-Identifier: Apache-2.0
// Empty completes immediately unless it is told otherwise.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_default_complete_immediately(_ r: Recorder) {
    r.record("default", Empty<Int, Never>().completeImmediately)
    r.record("default with types", Empty(outputType: Int.self, failureType: Never.self).completeImmediately)
}
