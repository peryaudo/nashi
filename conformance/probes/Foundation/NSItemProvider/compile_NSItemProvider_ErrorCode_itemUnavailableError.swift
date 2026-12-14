// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_ErrorCode_itemUnavailableError(_ r: Recorder) {
    _ = NSItemProvider.ErrorCode.itemUnavailableError
    r.record("compiled", true)
}
