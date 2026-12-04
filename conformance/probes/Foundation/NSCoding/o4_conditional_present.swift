// SPDX-License-Identifier: Apache-2.0
// O4: a conditional object that is also the strong one: both decode non-nil and === (b).
import Foundation
import ProbeKit

final class NSC_o4_conditional_present_Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let name: String
    var next: NSC_o4_conditional_present_Node?
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
        next = coder.decodeObject(of: NSC_o4_conditional_present_Node.self, forKey: "next")
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
        coder.encode(next, forKey: "next")
    }
}

final class NSC_o4_conditional_present_Holder: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    var strong: NSC_o4_conditional_present_Node?
    var weakRef: NSC_o4_conditional_present_Node?
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        strong = coder.decodeObject(of: NSC_o4_conditional_present_Node.self, forKey: "strong")
        weakRef = coder.decodeObject(of: NSC_o4_conditional_present_Node.self, forKey: "weak")
    }
    func encode(with coder: NSCoder) {
        coder.encode(strong, forKey: "strong")
        coder.encodeConditionalObject(weakRef, forKey: "weak")
    }
}

func probe_Foundation_NSCoding_o4_conditional_present(_ r: Recorder) {
    let holder = NSC_o4_conditional_present_Holder()
    let node = NSC_o4_conditional_present_Node(name: "both")
    holder.strong = node
    holder.weakRef = node

    let data = (try? NSKeyedArchiver.archivedData(withRootObject: holder, requiringSecureCoding: true)) ?? Data()
    let result = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_o4_conditional_present_Holder.self, from: data)
    r.record("non_nil", result != nil)
    r.record("strong_name", result?.strong?.name)
    r.record("weak_name", result?.weakRef?.name)
    r.record("identical", result.map { $0.strong != nil && $0.strong === $0.weakRef })
}
