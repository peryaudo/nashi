// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary:Sendable, in another form than the public probe compile_NSMutableDictionary_conforms_sendable.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_conforms_sendable_other(_ r: Recorder) {
    func send<T: Sendable>(_ value: T) -> Bool { true }
    let f: (NSMutableDictionary) -> Bool = { send($0) }
    _ = f
    r.record("conforms", true)
}
