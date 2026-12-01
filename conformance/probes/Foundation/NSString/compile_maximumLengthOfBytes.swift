// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_maximumLengthOfBytes(_ r: Recorder) {
    let f: (NSString) -> (UInt) -> Int = NSString.maximumLengthOfBytes(using:)
    _ = f
    r.record("compiled", true)
}
