// SPDX-License-Identifier: Apache-2.0
// Y15: an NSString subclass inheriting character(at:) archived with and without a class name mapping.
import Foundation
import ProbeKit

final class NSCy15_Str: NSString, @unchecked Sendable {
    private let store: String
    override init() { store = ""; super.init() }
    init(_ s: String) { store = s; super.init() }
    required init?(coder: NSCoder) { fatalError("unused") }
    required convenience init(stringLiteral value: String) { self.init(value) }
    override var length: Int { store.utf16.count }
    override func character(at index: Int) -> unichar { Array(store.utf16)[index] }
}

func probe_Foundation_NSCoding_y15_string_subclass_roundtrip(_ r: Recorder) {
    for mapped in [false, true] {
        let name = mapped ? "mapped" : "plain"
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        if mapped { archiver.setClassName("probe.y15.Str", for: NSCy15_Str.self) }
        archiver.encode(NSCy15_Str("hello"), forKey: "s")
        archiver.finishEncoding()
        guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { r.record(name + "_reader", false); continue }
        u.requiresSecureCoding = true
        let back = u.decodeObject(of: [NSString.self], forKey: "s") as? NSString
        r.record(name + "_value", back.map { $0 as String })
        r.record(name + "_failed", u.error != nil)
    }
}
