// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_rangeOfCharacter_options_range(_ r: Recorder) {
    let f: (NSString) -> (CharacterSet, NSString.CompareOptions, NSRange) -> NSRange = NSString.rangeOfCharacter(from:options:range:)
    _ = f
    r.record("compiled", true)
}
