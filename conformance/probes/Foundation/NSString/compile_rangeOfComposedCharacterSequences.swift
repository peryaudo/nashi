// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_rangeOfComposedCharacterSequences(_ r: Recorder) {
    let f: (NSString) -> (NSRange) -> NSRange = NSString.rangeOfComposedCharacterSequences(for:)
    _ = f
    r.record("compiled", true)
}
