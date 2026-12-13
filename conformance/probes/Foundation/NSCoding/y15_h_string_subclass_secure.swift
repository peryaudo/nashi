// SPDX-License-Identifier: Apache-2.0
// Y15: an NSString subclass with its own encode/decode, archived securely, with and without a class name mapping.
import Foundation
import ProbeKit

final class NSCy15h_Str: NSString, @unchecked Sendable {
    private let store: String
    override init() { store = ""; super.init() }
    init(_ s: String) { store = s; super.init() }
    required init?(coder: NSCoder) {
        store = (coder.decodeObject(of: NSString.self, forKey: "nscy15h.store") as String?) ?? ""
        super.init()
    }
    required convenience init(stringLiteral value: String) { self.init(value) }
    override class var supportsSecureCoding: Bool { true }
    override func encode(with coder: NSCoder) { coder.encode(store as NSString, forKey: "nscy15h.store") }
    override var length: Int { store.utf16.count }
    override func character(at index: Int) -> unichar { Array(store.utf16)[index] }
}

func probe_Foundation_NSCoding_y15_h_string_subclass_secure(_ r: Recorder) {
    for mapped in [false, true] {
        let name = mapped ? "mapped" : "plain"
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        if mapped { archiver.setClassName("probe.y15h.Str", for: NSCy15h_Str.self) }
        archiver.encode(NSCy15h_Str("hello"), forKey: "s")
        archiver.finishEncoding()
        r.record(name + "_archive_error", archiver.error != nil)
        guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { r.record(name + "_reader", false); continue }
        u.requiresSecureCoding = true
        if mapped { u.setClass(NSCy15h_Str.self, forClassName: "probe.y15h.Str") }
        let back = u.decodeObject(of: [NSString.self, NSCy15h_Str.self], forKey: "s") as? NSString
        r.record(name + "_value", back.map { $0 as String })
        r.record(name + "_is_subclass", back is NSCy15h_Str)
        r.record(name + "_failed", u.error != nil)
    }
}
