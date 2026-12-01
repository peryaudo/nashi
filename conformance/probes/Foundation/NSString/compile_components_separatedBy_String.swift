// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_components_separatedBy_String(_ r: Recorder) {
    let f: (NSString) -> (String) -> [String] = NSString.components(separatedBy:)
    _ = f
    r.record("compiled", true)
}
