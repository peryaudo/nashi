// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_init_string_String(_ r: Recorder) {
    let f: (String) -> NSString = NSString.init(string:)
    _ = f
    r.record("compiled", true)
}
