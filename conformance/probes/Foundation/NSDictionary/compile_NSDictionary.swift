// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary(_ r: Recorder) {
    let t: NSObject.Type = NSDictionary.self
    let value: NSDictionary = NSDictionary()
    _ = (t, value)
    r.record("compiled", true)
}
