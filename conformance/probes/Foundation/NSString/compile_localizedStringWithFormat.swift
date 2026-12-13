// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_localizedStringWithFormat(_ r: Recorder) {
    let f: (NSString, any CVarArg...) -> NSString = NSString.localizedStringWithFormat(_:_:)
    _ = f
    r.record("compiled", true)
}
