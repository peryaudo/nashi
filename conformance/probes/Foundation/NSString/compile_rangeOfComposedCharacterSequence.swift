// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_rangeOfComposedCharacterSequence(_ r: Recorder) {
    let f: (NSString) -> (Int) -> NSRange = NSString.rangeOfComposedCharacterSequence(at:)
    _ = f
    r.record("compiled", true)
}
