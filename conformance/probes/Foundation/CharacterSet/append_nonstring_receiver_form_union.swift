// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_append_nonstring_receiver_form_union(_ r: Recorder) {
    let points: [UInt32] = [0x21, 0x0400, 0xF600, 0x10400, 0x1F600]
    func record(_ left: CharacterSet, _ right: String, key: String) {
        r.record("\(key).before", points.map { left.contains(Unicode.Scalar($0)!) })
        var set = left
        set.formUnion(CharacterSet(charactersIn: right))
        let reference = set as NSCharacterSet
        let bitmap = reference.bitmapRepresentation
        let blocks = stride(from: 8192, to: bitmap.count, by: 8193)
        r.record("\(key).description", set.description)
        r.record("\(key).referenceIsMutableClass", reference is NSMutableCharacterSet)
        r.record("\(key).membership", points.map { set.contains(Unicode.Scalar($0)!) })
        r.record("\(key).referenceMembership", points.map { reference.longCharacterIsMember($0) })
        r.record("\(key).bitmapSize", bitmap.count)
        r.record("\(key).valueBitmapMatches", set.bitmapRepresentation == bitmap)
        r.record("\(key).blockPlanes", blocks.map { Int(bitmap[$0]) })
        r.record("\(key).blockSetBits", ([0] + blocks.map { $0 + 1 }).map { offset in
            bitmap[offset..<(offset + 8192)].reduce(0) { $0 + $1.nonzeroBitCount }
        })
        do {
            let payload = try NSKeyedArchiver.archivedData(withRootObject: reference, requiringSecureCoding: true)
            let plist = try PropertyListSerialization.propertyList(from: payload, options: [], format: nil)
            let objects = (plist as? [String: Any])?["$objects"] as? [Any] ?? []
            let dictionaries = objects.compactMap { $0 as? [String: Any] }
            r.record("\(key).archiveKeys", dictionaries.filter { $0["$class"] != nil }.map { $0.keys.sorted() })
        } catch {
            r.record("\(key).archiveSucceeded", false)
        }
    }

    let inputs = [("mixed", "!\u{1F600}\u{10400}"), ("supplementary", "\u{1F600}\u{10400}")]
    var bitmap = Data(repeating: 0, count: 8192)
    bitmap[12] = 2
    var promoted = CharacterSet(charactersIn: "\u{10000}\u{20001}")
    promoted.remove(charactersIn: "\u{20001}"..."\u{20001}")
    let receivers: [(String, CharacterSet)] = [
        ("predefined", .letters),
        ("bitmap", CharacterSet(bitmapRepresentation: bitmap)),
        ("range", CharacterSet(charactersIn: "a"..."z")),
        ("inverted", CharacterSet.letters.inverted),
        ("afterRangeRemoval", promoted),
    ]
    for (receiverKind, left) in receivers {
        for (inputKind, right) in inputs {
            record(left, right, key: "\(receiverKind).\(inputKind)")
        }
    }
}
