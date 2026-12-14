// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_template_filter(_ r: Recorder) {
    let _: (NSArray, NSPredicate, [String: Any]) -> [Any] = { source, template, bindings in
        source.filtered(using: template.withSubstitutionVariables(bindings))
    }
    r.record("compiles", true)
}
