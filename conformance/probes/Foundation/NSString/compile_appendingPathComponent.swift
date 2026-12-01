// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_appendingPathComponent(_ r: Recorder) {
    let f: (NSString) -> (String) -> String = NSString.appendingPathComponent(_:)
    _ = f
    r.record("compiled", true)
}
