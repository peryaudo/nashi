// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_capitalized(_ r: Recorder) {
    let path: KeyPath<NSString, String> = \NSString.capitalized
    _ = path
    r.record("compiled", true)
}
