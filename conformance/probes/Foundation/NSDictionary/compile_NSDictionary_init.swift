// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init(_ r: Recorder) {
    let f: () -> NSDictionary = { NSDictionary() }
    _ = f
    r.record("compiled", true)
}
