// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_sortDescriptor_unconstrained(_ r: Recorder) {
    func convert<Root>(_ descriptor: SortDescriptor<Root>) -> NSSortDescriptor {
        NSSortDescriptor(descriptor)
    }
    let declaration: (SortDescriptor<String>) -> NSSortDescriptor = convert
    _ = declaration
    r.record("compiled", true)
}
