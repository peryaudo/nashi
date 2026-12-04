// SPDX-License-Identifier: Apache-2.0
// O4: a conditional object not encoded elsewhere decodes to nil (a), beside an unrelated strong
// Node.
import Foundation
import ProbeKit

final class NSC_o4_conditional_absent_Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let name: String
    var next: NSC_o4_conditional_absent_Node?
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
        next = coder.decodeObject(of: NSC_o4_conditional_absent_Node.self, forKey: "next")
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
        coder.encode(next, forKey: "next")
    }
}

final class NSC_o4_conditional_absent_Holder: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    var strong: NSC_o4_conditional_absent_Node?
    var weakRef: NSC_o4_conditional_absent_Node?
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        strong = coder.decodeObject(of: NSC_o4_conditional_absent_Node.self, forKey: "strong")
        weakRef = coder.decodeObject(of: NSC_o4_conditional_absent_Node.self, forKey: "weak")
    }
    func encode(with coder: NSCoder) {
        coder.encode(strong, forKey: "strong")
        coder.encodeConditionalObject(weakRef, forKey: "weak")
    }
}

func probe_Foundation_NSCoding_o4_conditional_absent(_ r: Recorder) {
    let holder = NSC_o4_conditional_absent_Holder()
    let strong = NSC_o4_conditional_absent_Node(name: "strong")
    let weak = NSC_o4_conditional_absent_Node(name: "weak")
    holder.strong = strong
    holder.weakRef = weak

    let data = (try? NSKeyedArchiver.archivedData(withRootObject: holder, requiringSecureCoding: true)) ?? Data()
    let result = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_o4_conditional_absent_Holder.self, from: data)
    r.record("non_nil", result != nil)
    r.record("strong_name", result?.strong?.name)
    r.record("weak_name", result?.weakRef?.name)
    r.record("identical", result.map { $0.strong != nil && $0.strong === $0.weakRef })
}
