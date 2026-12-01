// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_path_withComponents(_ r: Recorder) {
    let f: ([String]) -> String = NSString.path(withComponents:)
    _ = f
    r.record("compiled", true)
}
