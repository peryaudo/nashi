// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_canBeConverted(_ r: Recorder) {
    let f: (NSString) -> (UInt) -> Bool = NSString.canBeConverted(to:)
    _ = f
    r.record("compiled", true)
}
