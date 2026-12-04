// SPDX-License-Identifier: Apache-2.0
// Y1: the copy(with:) calls setObject(_:forKey:) makes of a key of the probe's class on a dictionary that already has another key.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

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

func probe_Foundation_NSDictionary_y1_copies_setObject_other(_ r: Recorder) {
    let counter = Counter()
    let key = Key(3, counter)
    let m = NSMutableDictionary()
    m.setObject(num(1), forKey: str("other"))
    m.setObject(num(2), forKey: key)
    let stored = m.allKeys.first { $0 is Key } as AnyObject?
    r.record("copies", counter.copies)
    r.record("identical", stored === key)
}
