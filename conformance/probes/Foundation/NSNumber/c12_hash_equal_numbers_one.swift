// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c12_hash_equal_numbers_one(_ r: Recorder) {
    let base = NSNumber(value: Int(1))
    r.record("int8", NSNumber(value: Int8(1)).hash == base.hash)
    r.record("uint64", NSNumber(value: UInt64(1)).hash == base.hash)
    r.record("double", NSNumber(value: Double(1.0)).hash == base.hash)
    r.record("float", NSNumber(value: Float(1.0)).hash == base.hash)
    r.record("bool", NSNumber(value: true).hash == base.hash)
}
