// SPDX-License-Identifier: Apache-2.0
// Y1: the copy(with:) calls addEntries(from:) from a dictionary holding the key and another, into a dictionary that is not empty makes, counted from after the source was made, and whether the stored key is the source's key object.
import Foundation
import ProbeKit

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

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

func probe_Foundation_NSDictionary_y1_copies_addEntries_other(_ r: Recorder) {
    let counter = Counter()
    let key = Key(7, counter)
    let source = NSDictionary(objects: [num(1), num(2)], forKeys: [key, str("y")])
    let sourceKey = source.allKeys.first { $0 is Key } as AnyObject?
    counter.copies = 0
    let m = mutable([("x", num(9))])
    m.addEntries(from: source as! [AnyHashable: Any])
    let d: NSDictionary = m
    let stored = d.allKeys.first { $0 is Key } as AnyObject?
    r.record("copies", counter.copies)
    r.record("identical_to_source_key", stored === sourceKey)
    r.record("identical_to_key", stored === key)
}
