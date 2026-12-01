// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_rangeOfCharacter_options(_ r: Recorder) {
    let f: (NSString) -> (CharacterSet, NSString.CompareOptions) -> NSRange = NSString.rangeOfCharacter(from:options:)
    _ = f
    r.record("compiled", true)
}
