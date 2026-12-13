// SPDX-License-Identifier: Apache-2.0
// S3: which of the scalar unwrapping selectors an NSString answers.
import Foundation
import ProbeKit

func probe_Foundation_KVC_s3_string_unwrap_selectors(_ r: Recorder) {
    let string = "42" as NSString
    let names = [
        "boolValue",
        "charValue",
        "unsignedCharValue",
        "shortValue",
        "unsignedShortValue",
        "intValue",
        "unsignedIntValue",
        "longValue",
        "unsignedLongValue",
        "longLongValue",
        "unsignedLongLongValue",
        "floatValue",
        "doubleValue",
    ]
    for name in names {
        r.record(name, string.responds(to: NSSelectorFromString(name)))
    }
}
