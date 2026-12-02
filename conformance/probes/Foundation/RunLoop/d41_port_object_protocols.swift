// SPDX-License-Identifier: Apache-2.0
// D41: Port takes equality and hashing from NSObject: two ports are distinct and unequal, a port
// equals itself, and a port is an NSObject.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_d41_port_object_protocols(_ r: Recorder) {
    let a = Port()
    let b = Port()
    r.record("equal_self", a == a)
    r.record("equal_other", a == b)
    r.record("identical_other", a === b)
    r.record("set_count", Set([a, b, a]).count)
    r.record("is_nsobject", (a as AnyObject) is NSObject)
}
