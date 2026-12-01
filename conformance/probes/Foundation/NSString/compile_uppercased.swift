// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_uppercased(_ r: Recorder) {
    let path: KeyPath<NSString, String> = \NSString.uppercased
    _ = path
    r.record("compiled", true)
}
