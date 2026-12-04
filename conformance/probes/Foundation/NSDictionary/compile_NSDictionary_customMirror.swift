// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.customMirror, the requirement of CustomReflectable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_customMirror(_ r: Recorder) {
    func mirror<T: CustomReflectable>(_ value: T) -> Mirror { value.customMirror }
    let f: (NSDictionary) -> Mirror = { $0.customMirror }
    _ = (f, mirror(NSDictionary()))
    r.record("compiled", true)
}
