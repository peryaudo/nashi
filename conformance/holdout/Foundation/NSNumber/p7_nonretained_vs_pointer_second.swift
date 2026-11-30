// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class NSNumberProbeBoxP7b: NSObject {}

func probe_Foundation_NSNumber_p7_nonretained_vs_pointer_second(_ r: Recorder) {
    let object = NSNumberProbeBoxP7b()
    withExtendedLifetime(object) {
        let a = NSValue(nonretainedObject: object)
        let d = NSValue(pointer: Unmanaged.passUnretained(object).toOpaque())
        r.record("againstPointer", a.isEqual(to: d))
    }
}
