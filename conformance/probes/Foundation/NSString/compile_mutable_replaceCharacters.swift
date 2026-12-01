// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_mutable_replaceCharacters(_ r: Recorder) {
    let f: (NSMutableString) -> (NSRange, String) -> Void = NSMutableString.replaceCharacters(in:with:)
    _ = f
    r.record("compiled", true)
}
