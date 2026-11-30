// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c13_hash_values_bool(_ r: Recorder) {
    r.record("false", String(NSNumber(value: false).hash))
    r.record("true", String(NSNumber(value: true).hash))
}
