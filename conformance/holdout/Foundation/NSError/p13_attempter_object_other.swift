// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_p13_attempter_object_other_Attempter {}

func probe_Foundation_NSError_p13_attempter_object_other(_ r: Recorder) {
    let object = NSMutableArray()
    let e = NSError(domain: "probe.NSError.p13_attempter_object_other", code: 13, userInfo: [NSRecoveryAttempterErrorKey: object])
    let read = e.recoveryAttempter
    r.record("is_nil", read == nil)
    r.record("identical", read.map { $0 as AnyObject } === (object as AnyObject))
}
