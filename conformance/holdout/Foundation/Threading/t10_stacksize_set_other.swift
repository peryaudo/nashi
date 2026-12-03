// SPDX-License-Identifier: Apache-2.0
// T10: stackSize set on a new unstarted thread and read back, for 2097152, 65536 and 49152.
// The earlier source also set 20000, 12288 and 0; the oracle run of cycle 55 ended the
// process at 20000, a value above 16384 that is a multiple of 4096 but not of 16384 (its
// diagnostic asked for a multiple of the system page size), so the probe now sets only
// multiples of 16384.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t10_stacksize_set_other(_ r: Recorder) {
    func setAndRead(_ value: Int) -> Int {
        let t = Thread { }
        t.stackSize = value
        return t.stackSize
    }
    r.record("read_back", [2097152, 65536, 49152].map(setAndRead))
}
