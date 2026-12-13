// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h10_class_immutable_receiver(_ r: Recorder) {
    let result: AnyObject = NSString.localizedStringWithFormat("%@", "a" as NSString)
    r.record("isMutable", result is NSMutableString)
}
