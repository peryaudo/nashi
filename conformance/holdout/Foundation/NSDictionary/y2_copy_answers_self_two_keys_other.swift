// SPDX-License-Identifier: Apache-2.0
// Y2: with keys whose copy(with:) answers self, a value set for k1 then for an equal k2: the count, the value, which key is kept.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Counts the copy(with:) calls made of the keys or values that share it.
private final class Counter {
    var copies = 0
}

/// A key compared and hashed by one integer, counting its copies; copy(with:) answers a new
/// instance, or the receiver itself when `copyAnswersSelf` is set.
private final class Key: NSObject, NSCopying {
    let id: Int
    let counter: Counter
    let copyAnswersSelf: Bool
    init(_ id: Int, _ counter: Counter, copyAnswersSelf: Bool = false) {
        self.id = id
        self.counter = counter
        self.copyAnswersSelf = copyAnswersSelf
    }
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? Key else { return false }
        return other.id == id
    }
    override var hash: Int { id }
    func copy(with zone: NSZone? = nil) -> Any {
        counter.copies += 1
        return copyAnswersSelf ? self : Key(id, counter, copyAnswersSelf: copyAnswersSelf)
    }
}

func probe_Foundation_NSDictionary_y2_copy_answers_self_two_keys_other(_ r: Recorder) {
    let counter = Counter()
    let k1 = Key(5, counter, copyAnswersSelf: true)
    let k2 = Key(5, counter, copyAnswersSelf: true)
    let m = NSMutableDictionary()
    m.setObject(str("first"), forKey: k1)
    m.setObject(str("second"), forKey: k2)
    r.record("count", m.count)
    r.record("value", m.object(forKey: k1) as? String)
    let kept = m.allKeys.first as AnyObject?
    r.record("kept_is_k1", kept === k1)
    r.record("kept_is_k2", kept === k2)
}
