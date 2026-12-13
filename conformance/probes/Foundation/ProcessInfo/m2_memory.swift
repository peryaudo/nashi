// SPDX-License-Identifier: Apache-2.0
// M2: physicalMemory is positive and a multiple of the page size.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m2_memory(_ r: Recorder) {
    let m = ProcessInfo.processInfo.physicalMemory
    let page = UInt64(sysconf(Int32(_SC_PAGESIZE)))
    r.record("positive", m > 0)
    r.record("multiple_of_page", m % page == 0)
}
