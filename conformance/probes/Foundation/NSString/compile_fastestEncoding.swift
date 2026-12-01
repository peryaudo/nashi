// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_fastestEncoding(_ r: Recorder) {
    let path: KeyPath<NSString, UInt> = \NSString.fastestEncoding
    _ = path
    r.record("compiled", true)
}
