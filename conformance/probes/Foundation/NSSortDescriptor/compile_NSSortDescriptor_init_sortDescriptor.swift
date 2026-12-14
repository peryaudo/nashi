// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_sortDescriptor(_ r: Recorder) {
    let declaration: (SortDescriptor<NSString>) -> NSSortDescriptor = { NSSortDescriptor($0) }
    _ = declaration
    r.record("compiled", true)
}
