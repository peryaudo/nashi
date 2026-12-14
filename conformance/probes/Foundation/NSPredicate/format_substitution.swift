// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_substitution(_ r: Recorder) {
    let single = NSPredicate(format: "a == $v")
    let compound = NSPredicate(format: "a == $v AND b == $w")
    r.record("single", single.withSubstitutionVariables(["v": "x"]).predicateFormat)
    r.record("compound", compound.withSubstitutionVariables(["v": 1, "w": NSNull()]).predicateFormat)
    r.record("original", compound.predicateFormat)
}
