// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_ErrorCode_init_rawValue(_ r: Recorder) {
    let _: NSItemProvider.ErrorCode? = NSItemProvider.ErrorCode(rawValue: -1)
    r.record("compiled", true)
}
