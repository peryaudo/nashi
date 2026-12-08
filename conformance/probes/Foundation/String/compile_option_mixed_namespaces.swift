// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_option_mixed_namespaces(_ r: Recorder) {
    let compare: String.CompareOptions = [NSString.CompareOptions.literal, .numeric]
    let enumeration: String.EnumerationOptions = [NSString.EnumerationOptions.substringNotRequired, .byLines]
    let nsCompare: NSString.CompareOptions = [String.CompareOptions.backwards, .diacriticInsensitive]
    let nsEnumeration: NSString.EnumerationOptions = [String.EnumerationOptions.byParagraphs, .localized]
    r.record("compare", compare.rawValue)
    r.record("enumeration", enumeration.rawValue)
    r.record("nsCompare", nsCompare.rawValue)
    r.record("nsEnumeration", nsEnumeration.rawValue)
}
