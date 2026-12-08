// SPDX-License-Identifier: Apache-2.0
// C7: init(set:copyItems: false) on two copying members: calls and identity.
import Foundation
import ProbeKit

/// A member that compares and hashes one integer, adopts NSCopying and counts its copy(with:) calls.
private final class CopyBox: NSObject, NSCopying {
    let v: Int
    let answersSelf: Bool
    var copies = 0
    init(_ v: Int, answersSelf: Bool = false) {
        self.v = v
        self.answersSelf = answersSelf
        super.init()
    }
    override var hash: Int { v }
    override func isEqual(_ object: Any?) -> Bool { (object as? CopyBox)?.v == v }
    func copy(with zone: NSZone? = nil) -> Any {
        copies += 1
        return answersSelf ? self : CopyBox(v)
    }
}

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_c7_copyitems_false_other(_ r: Recorder) {
    let a = CopyBox(8)
    let b = CopyBox(9)
    let src = NSSet(array: [a, b])
    let s = NSSet(set: src as! Set<AnyHashable>, copyItems: false)
    r.record("copies", [a.copies, b.copies])
    r.record("member_is_original", same(s.member(CopyBox(8)), a))
}
