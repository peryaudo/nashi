// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_option_typealiases_other_members(_ r: Recorder) {
    let options: String.CompareOptions = [NSString.CompareOptions.numeric, .backwards]
    let styles: String.EnumerationOptions = [NSString.EnumerationOptions.bySentences, .substringNotRequired]
    let encoding: String.Encoding = .utf16
    let transform: StringTransform = .toLatin
    _ = (options, styles, encoding, transform)
    r.record("compiled", true)
    r.record("options", options.rawValue)
    r.record("styles", styles.rawValue)
}
