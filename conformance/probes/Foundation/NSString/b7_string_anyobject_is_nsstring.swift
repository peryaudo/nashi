// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b7_string_anyobject_is_nsstring(_ r: Recorder) {
    let s = "hello"
    r.record("is", (s as AnyObject) is NSString)
}
