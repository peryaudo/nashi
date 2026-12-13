// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_repeated_separators(_ r: Recorder) {
    r.record("odd", "a,,,b".components(separatedBy: ",,"))
    r.record("only", ",,,,".components(separatedBy: ",,"))
    r.record("threeChars", "1-->2-->-->3".components(separatedBy: "-->"))
    r.record("overlap", "aaaa".components(separatedBy: "aaa"))
}
