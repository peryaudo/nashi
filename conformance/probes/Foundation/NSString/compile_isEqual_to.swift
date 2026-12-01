// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_isEqual_to(_ r: Recorder) {
    let f: (NSString) -> (String) -> Bool = NSString.isEqual(to:)
    _ = f
    r.record("compiled", true)
}
