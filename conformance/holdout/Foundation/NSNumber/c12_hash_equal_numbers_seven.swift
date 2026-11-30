// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c12_hash_equal_numbers_seven(_ r: Recorder) {
    let base = NSNumber(value: Int(7))
    r.record("int8", NSNumber(value: Int8(7)).hash == base.hash)
    r.record("uint64", NSNumber(value: UInt64(7)).hash == base.hash)
    r.record("double", NSNumber(value: Double(7.0)).hash == base.hash)
    r.record("float", NSNumber(value: Float(7.0)).hash == base.hash)
}
