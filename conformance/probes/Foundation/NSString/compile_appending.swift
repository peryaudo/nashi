// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_appending(_ r: Recorder) {
    let f: (NSString) -> (String) -> String = NSString.appending(_:)
    _ = f
    r.record("compiled", true)
}
