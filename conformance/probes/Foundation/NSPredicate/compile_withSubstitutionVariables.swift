// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.withSubstitutionVariables(_:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_withSubstitutionVariables(_ r: Recorder) {
    let _: (NSPredicate) -> ([String : Any]) -> NSPredicate = NSPredicate.withSubstitutionVariables(_:)
    r.record("compiles", true)
}
