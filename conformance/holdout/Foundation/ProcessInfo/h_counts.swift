// SPDX-License-Identifier: Apache-2.0
// Holdout: counts at least one.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_counts(_ r: Recorder) {
    r.record("processor_ge_1", ProcessInfo.processInfo.processorCount >= 1)
}
