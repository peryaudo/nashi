// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_ErrorCode_unexpectedValueClassError(_ r: Recorder) {
    _ = NSItemProvider.ErrorCode.unexpectedValueClassError
    r.record("compiled", true)
}
