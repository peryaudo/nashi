// SPDX-License-Identifier: Apache-2.0
// Y1: the copy(with:) calls setObject(_:forKey:) makes of a key of the probe's class, and whether the stored key is the one passed.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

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

func probe_Foundation_NSDictionary_y1_copies_setObject(_ r: Recorder) {
    let counter = Counter()
    let key = Key(7, counter)

    let m = NSMutableDictionary()
    m.setObject(num(1), forKey: key)
    let d: NSDictionary = m

    r.record("copies", counter.copies)
    r.record("identical", (d.allKeys.first as AnyObject?) === key)
}
