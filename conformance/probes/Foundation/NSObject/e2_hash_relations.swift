// SPDX-License-Identifier: Apache-2.0
// E2: hash against the address, hashValue and two objects.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func masked(_ text: String, _ o: AnyObject) -> String { text.replacingOccurrences(of: hex(o), with: "ADDR") }


func probe_Foundation_NSObject_e2_hash_relations(_ r: Recorder) {
    let a = NSObject()
    let b = NSObject()
    r.record("hash_is_address", a.hash == Int(bitPattern: address(a)))
    r.record("hashValue_is_hash", a.hashValue == a.hash)
    r.record("hash_equal_for_two", a.hash == b.hash)
    var h1 = Hasher()
    h1.combine(a.hash)
    var h2 = Hasher()
    a.hash(into: &h2)
    r.record("hash_into_is_combine_of_hash", h1.finalize() == h2.finalize())
}
