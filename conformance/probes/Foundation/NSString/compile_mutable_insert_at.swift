// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_mutable_insert_at(_ r: Recorder) {
    let f: (NSMutableString) -> (String, Int) -> Void = NSMutableString.insert(_:at:)
    _ = f
    r.record("compiled", true)
}
