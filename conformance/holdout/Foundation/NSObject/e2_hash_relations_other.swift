// SPDX-License-Identifier: Apache-2.0
// E2: as e2_hash_relations, with a subclass instance.
import Foundation
import ProbeKit

private func address(_ o: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()) }
private func hex(_ o: AnyObject) -> String { String(address(o), radix: 16) }
private func masked(_ text: String, _ o: AnyObject) -> String { text.replacingOccurrences(of: hex(o), with: "ADDR") }


private final class E2Sub: NSObject {}

func probe_Foundation_NSObject_e2_hash_relations_other(_ r: Recorder) {
    let a = E2Sub()
    r.record("hash_is_address", a.hash == Int(bitPattern: address(a)))
    r.record("hashValue_is_hash", a.hashValue == a.hash)
    r.record("set_of_same_object", Set([a, a]).count)
}
