// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSData conforms to NSCopying and NSMutableCopying.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_conformances_NSData(_ r: Recorder) {
    func need<T: NSCopying & NSMutableCopying>(_: T.Type) {}
    need(NSData.self)
    r.record("compiles", true)
}
