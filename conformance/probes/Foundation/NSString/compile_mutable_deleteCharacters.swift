// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_mutable_deleteCharacters(_ r: Recorder) {
    let f: (NSMutableString) -> (NSRange) -> Void = NSMutableString.deleteCharacters(in:)
    _ = f
    r.record("compiled", true)
}
