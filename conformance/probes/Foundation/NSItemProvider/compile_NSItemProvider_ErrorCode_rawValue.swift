// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_ErrorCode_rawValue(_ r: Recorder) {
    let _: Int = NSItemProvider.ErrorCode.unknownError.rawValue
    r.record("compiled", true)
}
