// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary(_ r: Recorder) {
    let t: NSDictionary.Type = NSMutableDictionary.self
    let value: NSMutableDictionary = NSMutableDictionary()
    _ = (t, value)
    r.record("compiled", true)
}
