// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_mutable_append(_ r: Recorder) {
    let f: (NSMutableString) -> (String) -> Void = NSMutableString.append(_:)
    _ = f
    r.record("compiled", true)
}
