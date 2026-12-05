// SPDX-License-Identifier: Apache-2.0
// C6: NSArray(array:copyItems: true) with CopyBoxes answering a new instance: calls, identity, equality.
import Foundation
import ProbeKit

/// Whether the elements of an NSArray are, in order, the very objects given.
private func allSame(_ a: NSArray, _ objects: [AnyObject]) -> [Bool] {
    (0..<a.count).map { $0 < objects.count && (a.object(at: $0) as AnyObject) === objects[$0] }
}

/// An object of the probe's own that adopts NSCopying and counts the copy(with:) calls it receives; copy(with:) answers a new instance, or self when asked to.
private final class CopyBox: NSObject, NSCopying {
    let v: Int
    let answersSelf: Bool
    var copies = 0
    init(_ v: Int, answersSelf: Bool = false) {
        self.v = v
        self.answersSelf = answersSelf
    }
    func copy(with zone: NSZone? = nil) -> Any {
        copies += 1
        return answersSelf ? self : CopyBox(v, answersSelf: answersSelf)
    }
    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CopyBox else { return false }
        return other.v == v
    }
    override var hash: Int { v }
}

func probe_Foundation_NSArray_c6_copyItems_true_new(_ r: Recorder) {
    let boxes = [CopyBox(1), CopyBox(2), CopyBox(3)]
    let a = NSArray(array: boxes, copyItems: true)
    r.record("copies", boxes.map { $0.copies })
    r.record("identical", allSame(a, boxes))
    r.record("equal", (0..<a.count).map { boxes[$0].isEqual(a.object(at: $0)) })
}
