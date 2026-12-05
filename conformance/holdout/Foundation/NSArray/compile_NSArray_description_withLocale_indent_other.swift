// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.description(withLocale:indent:), in another form than the public probe compile_NSArray_description_withLocale_indent.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_description_withLocale_indent_other(_ r: Recorder) {
    let s: String = NSArray().description(withLocale: nil, indent: 1)
    _ = s
    r.record("compiled", true)
}
