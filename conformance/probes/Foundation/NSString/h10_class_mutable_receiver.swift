// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h10_class_mutable_receiver(_ r: Recorder) {
    let result: AnyObject = NSMutableString.localizedStringWithFormat("%@", "a" as NSString)
    r.record("isMutable", result is NSMutableString)
}
