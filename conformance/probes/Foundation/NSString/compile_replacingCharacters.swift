// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_replacingCharacters(_ r: Recorder) {
    let f: (NSString) -> (NSRange, String) -> String = NSString.replacingCharacters(in:with:)
    _ = f
    r.record("compiled", true)
}
