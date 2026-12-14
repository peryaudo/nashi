// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_insert(_ r: Recorder) {
    let _: (inout NSString.EnumerationOptions, NSString.EnumerationOptions) -> (inserted: Bool, memberAfterInsert: NSString.EnumerationOptions) = { options, other in
        options.insert(other)
    }
    r.record("compiled", true)
}
