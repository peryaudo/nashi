// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.description(withLocale:indent:), in another form than the public probe compile_NSDictionary_description_withLocale_indent.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_description_withLocale_indent_other(_ r: Recorder) {
    let f: (NSDictionary, Int) -> String = { $0.description(withLocale: nil, indent: $1) }
    _ = f
    r.record("compiled", true)
}
