// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_cross_plane_exclusion_lifecycle_mutable(_ r: Recorder) {
    let points: [UInt32] = [
        0x1FFFB, 0x1FFFC, 0x1FFFD, 0x1FFFE, 0x1FFFF, 0x20000, 0x20001, 0x20002,
        0x2FFFB, 0x2FFFC, 0x2FFFD, 0x2FFFE, 0x2FFFF, 0x30000,
    ]
    let inputs = [
        ("edgePair", "\u{1FFFF}\u{20000}"),
        ("earlierStart", "\u{1FFFC}\u{1FFFD}\u{1FFFE}\u{1FFFF}\u{20000}\u{20001}"),
    ]

    func record(_ bitmap: Data, key: String, contains: (UInt32) -> Bool) {
        r.record("\(key).membership", points.map(contains))
        let headers = stride(from: 8192, to: bitmap.count, by: 8193)
        for plane in 1...2 {
            let runs = headers.first { Int(bitmap[$0]) == plane }.map { header in
                // Each pair starts a run of identical bytes in the 8192-byte block.
                let bytes = Array(bitmap[(header + 1)..<(header + 8193)])
                return bytes.indices.compactMap { index -> [Int]? in
                    guard index == 0 || bytes[index] != bytes[index - 1] else { return nil }
                    return [index, Int(bytes[index])]
                }
            }
            r.record("\(key).plane\(plane)ByteRuns", runs)
        }
    }

    func matchingSet(bitmap: Data, contains: (UInt32) -> Bool) -> CharacterSet {
        var bytes = bitmap
        let headers = stride(from: 8192, to: bitmap.count, by: 8193)
        for plane in 1...2 {
            guard let header = headers.first(where: { Int(bytes[$0]) == plane }) else { continue }
            let base = UInt32(plane) << 16
            for byte in 0..<8192 {
                var members: UInt8 = 0
                for bit in 0..<8 {
                    if contains(base + UInt32(byte * 8 + bit)) {
                        members |= 1 << bit
                    }
                }
                bytes[header + 1 + byte] = members
            }
        }
        return CharacterSet(bitmapRepresentation: bytes)
    }

    func recordCoding(_ set: CharacterSet, reference: NSCharacterSet, key: String) {
        do {
            let data = try JSONEncoder().encode(set)
            let decoded = try JSONDecoder().decode(CharacterSet.self, from: data)
            record(decoded.bitmapRepresentation, key: key + ".codable") {
                decoded.contains(Unicode.Scalar($0)!)
            }
            r.record("\(key).codable.equal", set == decoded)
        } catch {
            r.record("\(key).codable.decoded", false)
        }

        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: reference, requiringSecureCoding: true)
            if let copy = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSCharacterSet.self, from: data) {
                record(copy.bitmapRepresentation, key: key + ".archive", contains: copy.longCharacterIsMember)
                r.record("\(key).archive.equal", reference.isEqual(copy))
            } else {
                r.record("\(key).archive.decoded", false)
            }
        } catch {
            r.record("\(key).archive.decoded", false)
        }

        if let copy = reference.copy() as? NSCharacterSet {
            record(copy.bitmapRepresentation, key: key + ".copy", contains: copy.longCharacterIsMember)
            let bridged = copy as CharacterSet
            record(bridged.bitmapRepresentation, key: key + ".bridgedCopy") {
                bridged.contains(Unicode.Scalar($0)!)
            }
            r.record("\(key).bridgedCopy.equal", set == bridged)
        }
    }

    func makeReceiver(_ input: String) -> NSMutableCharacterSet {
        let set = NSMutableCharacterSet(charactersIn: "ab")
        set.invert()
        set.addCharacters(in: input)
        return set
    }

    func recordReference(_ set: NSCharacterSet, key: String) {
        record(set.bitmapRepresentation, key: key, contains: set.longCharacterIsMember)
    }

    for (key, input) in inputs {
        let original = makeReceiver(input)
        recordReference(original, key: key + ".original")
        let matching = matchingSet(bitmap: original.bitmapRepresentation, contains: original.longCharacterIsMember)
        let bridged = original as CharacterSet
        record(bridged.bitmapRepresentation, key: key + ".bridge") {
            bridged.contains(Unicode.Scalar($0)!)
        }
        r.record("\(key).equal", original.isEqual(matching as NSCharacterSet))
        r.record("\(key).equalHash", original.hash == (matching as NSCharacterSet).hash)
        recordCoding(bridged, reference: original, key: key)

        let operand = CharacterSet(charactersIn: "\u{20000}"..."\u{20000}")
        let union = makeReceiver(input)
        union.formUnion(with: operand)
        recordReference(union, key: key + ".union")
        let intersection = makeReceiver(input)
        intersection.formIntersection(with: operand.inverted)
        recordReference(intersection, key: key + ".intersection")
        let subtracted = bridged.subtracting(operand)
        record(subtracted.bitmapRepresentation, key: key + ".subtract") {
            subtracted.contains(Unicode.Scalar($0)!)
        }
        let inverted = makeReceiver(input)
        inverted.invert()
        recordReference(inverted, key: key + ".invert")

        for scalar in [0x20000, 0x2FFFF] {
            let inserted = makeReceiver(input)
            inserted.addCharacters(in: String(Unicode.Scalar(scalar)!))
            recordReference(inserted, key: "\(key).insert.\(scalar)")
            let removed = makeReceiver(input)
            removed.removeCharacters(in: String(Unicode.Scalar(scalar)!))
            recordReference(removed, key: "\(key).remove.\(scalar)")
        }
    }
}
