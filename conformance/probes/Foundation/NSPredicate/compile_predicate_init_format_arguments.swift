// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.init(format:arguments:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_init_format_arguments(_ r: Recorder) {
    let _: (String, CVaListPointer) -> NSPredicate = NSPredicate.init(format:arguments:)
    r.record("compiles", true)
}
