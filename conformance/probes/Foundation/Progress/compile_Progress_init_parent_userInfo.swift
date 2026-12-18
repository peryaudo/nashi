// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_init_parent_userInfo(_ r: Recorder) {
    let _: Progress = Progress(parent: nil, userInfo: [:]); let _: Progress = Progress(parent: nil)
    r.record("compiled", true)
}
