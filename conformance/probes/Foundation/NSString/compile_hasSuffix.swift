// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_hasSuffix(_ r: Recorder) {
    let f: (NSString) -> (String) -> Bool = NSString.hasSuffix(_:)
    _ = f
    r.record("compiled", true)
}
