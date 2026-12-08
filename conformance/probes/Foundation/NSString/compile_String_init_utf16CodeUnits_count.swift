// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_String_init_utf16CodeUnits_count(_ r: Recorder) {
    let f: (UnsafePointer<unichar>, Int) -> String = String.init(utf16CodeUnits:count:)
    _ = f
    r.record("compiled", true)
}
