// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_rangeOfCharacter(_ r: Recorder) {
    let f: (NSString) -> (CharacterSet) -> NSRange = NSString.rangeOfCharacter(from:)
    _ = f
    r.record("compiled", true)
}
