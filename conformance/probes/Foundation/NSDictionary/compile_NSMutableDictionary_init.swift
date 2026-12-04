// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init(_ r: Recorder) {
    let f: () -> NSMutableDictionary = { NSMutableDictionary() }
    _ = f
    r.record("compiled", true)
}
