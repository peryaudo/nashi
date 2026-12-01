// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_hasPrefix(_ r: Recorder) {
    let f: (NSString) -> (String) -> Bool = NSString.hasPrefix(_:)
    _ = f
    r.record("compiled", true)
}
