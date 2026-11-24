// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_option_typealiases_interchange(_ r: Recorder) {
    let options: String.CompareOptions = [NSString.CompareOptions.caseInsensitive, .anchored]
    let styles: String.EnumerationOptions = [NSString.EnumerationOptions.byWords, .reverse]
    let encoding: String.Encoding = .utf8
    let transform: StringTransform = .stripDiacritics
    _ = (options, styles, encoding, transform)
    r.record("compiled", true)
}
