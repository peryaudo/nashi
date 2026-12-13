// SPDX-License-Identifier: Apache-2.0
// Holdout: three reads are pairwise different.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_unique_strings_three(_ r: Recorder) {
    let s = [ProcessInfo.processInfo.globallyUniqueString, ProcessInfo.processInfo.globallyUniqueString, ProcessInfo.processInfo.globallyUniqueString]
    r.record("distinct", Set(s).count)
}
