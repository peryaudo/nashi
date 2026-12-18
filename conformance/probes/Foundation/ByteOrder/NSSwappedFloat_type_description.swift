// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedFloat_type_description(_ r: Recorder) {
    r.record("describing", String(describing: NSSwappedFloat.self))
    r.record("reflecting", String(reflecting: NSSwappedFloat.self))
}
