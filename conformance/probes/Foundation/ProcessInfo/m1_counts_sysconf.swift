// SPDX-License-Identifier: Apache-2.0
// M1: counts equal sysconf values.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m1_counts_sysconf(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    r.record("processor", p.processorCount == sysconf(Int32(_SC_NPROCESSORS_CONF)))
    r.record("active", p.activeProcessorCount == sysconf(Int32(_SC_NPROCESSORS_ONLN)))
}
