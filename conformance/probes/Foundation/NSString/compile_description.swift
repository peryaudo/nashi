// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_description(_ r: Recorder) {
    let path: KeyPath<NSString, String> = \NSString.description
    _ = path
    r.record("compiled", true)
}
