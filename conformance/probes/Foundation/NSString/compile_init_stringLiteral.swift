// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_init_stringLiteral(_ r: Recorder) {
    let f: (StaticString) -> NSString = NSString.init(stringLiteral:)
    _ = f
    r.record("compiled", true)
}
