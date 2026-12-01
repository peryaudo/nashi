// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_deletingLastPathComponent(_ r: Recorder) {
    let path: KeyPath<NSString, String> = \NSString.deletingLastPathComponent
    _ = path
    r.record("compiled", true)
}
