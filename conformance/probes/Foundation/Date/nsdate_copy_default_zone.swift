// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nsdate_copy_default_zone(_ r: Recorder) {
    let date = NSDate()
    let viaObject = date.copy() as AnyObject
    let viaDefault = date.copy(with: nil) as AnyObject
    r.record("objectCopyIsNSDate", viaObject is NSDate)
    r.record("sameObject", viaObject === viaDefault)
    withExtendedLifetime(date) {}
}
