// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_formIntersection(_ r: Recorder) {
    let _: (inout NSString.EnumerationOptions, NSString.EnumerationOptions) -> Void = { options, other in
        options.formIntersection(other)
    }
    r.record("compiled", true)
}
