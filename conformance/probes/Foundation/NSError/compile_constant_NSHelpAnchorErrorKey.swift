// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_constant_NSHelpAnchorErrorKey(_ r: Recorder) {
    let value: String = NSHelpAnchorErrorKey
    _ = value
    r.record("compiled", true)
}
