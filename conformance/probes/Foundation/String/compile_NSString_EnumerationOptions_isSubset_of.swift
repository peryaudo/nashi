// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_isSubset_of(_ r: Recorder) {
    let _: (NSString.EnumerationOptions, NSString.EnumerationOptions) -> Bool = { options, other in
        options.isSubset(of: other)
    }
    r.record("compiled", true)
}
