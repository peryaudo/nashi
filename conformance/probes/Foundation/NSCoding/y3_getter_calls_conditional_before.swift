// SPDX-License-Identifier: Apache-2.0
// Y3: how often classForKeyedArchiver runs; writes made outside the getter: conditional_before.
import Foundation
import ProbeKit

final class NSC_y3_calls_conditional_before_Node: NSObject, NSCoding {
    nonisolated(unsafe) static var calls: [String: Int] = [:]
    var tag = "a"
    var value = 5
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init(); value = coder.decodeInteger(forKey: "f") }
    func encode(with coder: NSCoder) { coder.encode(value, forKey: "f") }
    override var classForKeyedArchiver: AnyClass? {
        Self.calls[tag, default: 0] += 1
        return type(of: self)
    }
}

func probe_Foundation_NSCoding_y3_getter_calls_conditional_before(_ r: Recorder) {
    typealias N = NSC_y3_calls_conditional_before_Node
    let a = N()
    a.tag = "a"
    let b = N()
    b.tag = "b"
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encodeConditionalObject(a, forKey: "y"); archiver.encode(a, forKey: "x")
    r.record("after_writes", N.calls)
    archiver.finishEncoding()
    r.record("after_finish", N.calls)
    let data = archiver.encodedData
    var objectCount = -1
    var topKeys: [String] = []
    if let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
       let top = plist as? [String: Any] {
        objectCount = ((top["$objects"] as? [Any]) ?? []).count
        topKeys = (top["$top"] as? [String: Any] ?? [:]).keys.sorted()
    }
    r.record("object_count", objectCount)
    r.record("top_keys", topKeys)
}
