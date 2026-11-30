// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class NSNumberProbeBoxP7: NSObject {}

func probe_Foundation_NSNumber_p7_nonretained_equality(_ r: Recorder) {
    let first = NSNumberProbeBoxP7()
    let second = NSNumberProbeBoxP7()
    withExtendedLifetime((first, second)) {
        let a = NSValue(nonretainedObject: first)
        let b = NSValue(nonretainedObject: first)
        let c = NSValue(nonretainedObject: second)
        let d = NSValue(pointer: Unmanaged.passUnretained(first).toOpaque())
        r.record("sameObject", a.isEqual(to: b))
        r.record("otherObject", a.isEqual(to: c))
        r.record("againstPointer", a.isEqual(to: d))
    }
}
