// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_formSymmetricDifference(_ r: Recorder) {
    let _: (inout NSString.EnumerationOptions, NSString.EnumerationOptions) -> Void = { options, other in
        options.formSymmetricDifference(other)
    }
    r.record("compiled", true)
}
