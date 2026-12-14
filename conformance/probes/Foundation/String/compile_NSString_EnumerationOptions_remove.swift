// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_remove(_ r: Recorder) {
    let _: (inout NSString.EnumerationOptions, NSString.EnumerationOptions) -> NSString.EnumerationOptions? = { options, other in
        options.remove(other)
    }
    r.record("compiled", true)
}
