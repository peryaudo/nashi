// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_init_coder(_ r: Recorder) {
    let initialize: (NSCoder) -> NSMutableAttributedString? = NSMutableAttributedString.init(coder:)
    _ = initialize
    r.record("compiled", true)
}
