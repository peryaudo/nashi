// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSPredicate(_ r: Recorder) {
    let _: NSPredicate.Type = NSPredicate.self
    r.record("compiles", true)
}
