// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_pathExtension(_ r: Recorder) {
    let path: KeyPath<NSString, String> = \NSString.pathExtension
    _ = path
    r.record("compiled", true)
}
