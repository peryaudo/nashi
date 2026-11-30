// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class NSNumberProbeBoxP5: NSObject {}

func probe_Foundation_NSNumber_p5_nonretained_round_trip(_ r: Recorder) {
    let object = NSNumberProbeBoxP5()
    withExtendedLifetime(object) {
        let v = NSValue(nonretainedObject: object)
        r.record("same", (v.nonretainedObjectValue as? NSNumberProbeBoxP5) === object)
        r.record("objCType", String(cString: v.objCType))
    }
}
