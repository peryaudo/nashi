// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_smallestEncoding(_ r: Recorder) {
    let path: KeyPath<NSString, UInt> = \NSString.smallestEncoding
    _ = path
    r.record("compiled", true)
}
