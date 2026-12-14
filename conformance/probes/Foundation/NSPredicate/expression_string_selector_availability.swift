// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_string_selector_availability(_ r: Recorder) {
    let receiver = NSString(string: "Sample")
    for name in ["hasPrefix:", "hasSuffix:", "uppercaseString", "lowercaseString"] {
        r.record(name, receiver.responds(to: NSSelectorFromString(name)))
    }
}
