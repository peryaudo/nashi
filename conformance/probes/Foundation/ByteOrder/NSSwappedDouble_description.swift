// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedDouble_description(_ r: Recorder) {
    let value = NSSwappedDouble(v: 1)
    r.record("describing", String(describing: value))
    r.record("reflecting", String(reflecting: value))
}
