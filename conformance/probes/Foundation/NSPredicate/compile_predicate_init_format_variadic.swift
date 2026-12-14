// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.init(format:_:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_init_format_variadic(_ r: Recorder) {
    let _: (String, any CVarArg) -> NSPredicate = { NSPredicate(format: $0, $1) }
    r.record("compiles", true)
}
