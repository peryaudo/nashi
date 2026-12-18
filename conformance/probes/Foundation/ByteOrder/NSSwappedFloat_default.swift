// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedFloat_default(_ r: Recorder) {
    let value = NSSwappedFloat()
    r.record("field", String(value.v, radix: 16))
}
