// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_coder(_ r: Recorder) {
    let declaration: (NSCoder) -> NSSortDescriptor? = NSSortDescriptor.init(coder:)
    _ = declaration
    r.record("compiled", true)
}
