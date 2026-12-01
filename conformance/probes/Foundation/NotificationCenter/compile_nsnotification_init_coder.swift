// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_nsnotification_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSNotification? = NSNotification.init(coder:)
    _ = f
    r.record("compiled", true)
}
