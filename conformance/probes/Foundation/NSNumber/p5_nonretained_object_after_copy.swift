// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class NSNumberProbeBoxP5c: NSObject {}

func probe_Foundation_NSNumber_p5_nonretained_object_after_copy(_ r: Recorder) {
    let object = NSNumberProbeBoxP5c()
    withExtendedLifetime(object) {
        let v = NSValue(nonretainedObject: object)
        let copied = v.copy() as! NSValue
        r.record("same", (copied.nonretainedObjectValue as? NSNumberProbeBoxP5c) === object)
        r.record("isEqual", copied.isEqual(to: v))
    }
}
