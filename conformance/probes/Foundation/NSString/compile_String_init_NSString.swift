// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_String_init_NSString(_ r: Recorder) {
    let f: (NSString) -> String = String.init(_:)
    _ = f
    r.record("compiled", true)
}
