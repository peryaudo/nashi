// SPDX-License-Identifier: Apache-2.0
// M2: physicalMemory against the page count and page size of sysconf.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m2_memory_sysconf(_ r: Recorder) {
    let pages = UInt64(sysconf(Int32(_SC_PHYS_PAGES)))
    let page = UInt64(sysconf(Int32(_SC_PAGESIZE)))
    r.record("equal", ProcessInfo.processInfo.physicalMemory == pages * page)
}
