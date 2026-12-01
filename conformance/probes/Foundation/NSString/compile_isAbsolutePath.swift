// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_isAbsolutePath(_ r: Recorder) {
    let path: KeyPath<NSString, Bool> = \NSString.isAbsolutePath
    _ = path
    r.record("compiled", true)
}
