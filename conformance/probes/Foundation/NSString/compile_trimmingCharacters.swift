// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_trimmingCharacters(_ r: Recorder) {
    let f: (NSString) -> (CharacterSet) -> String = NSString.trimmingCharacters(in:)
    _ = f
    r.record("compiled", true)
}
