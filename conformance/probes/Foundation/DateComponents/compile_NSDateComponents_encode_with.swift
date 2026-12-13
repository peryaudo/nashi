// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_encode_with(_ r: Recorder) {
    let f: (NSDateComponents) -> (NSCoder) -> Void = NSDateComponents.encode(with:)
    _ = f
    r.record("compiled", true)
}
