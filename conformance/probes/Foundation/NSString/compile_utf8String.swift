// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_utf8String(_ r: Recorder) {
    let path: KeyPath<NSString, UnsafePointer<CChar>?> = \NSString.utf8String
    _ = path
    r.record("compiled", true)
}
