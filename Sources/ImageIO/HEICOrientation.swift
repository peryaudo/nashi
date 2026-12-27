// SPDX-License-Identifier: Apache-2.0
internal import FoundationEssentials

// Item property associations in the ISO Base Media File Format.
enum HEICOrientation {
    private struct Box {
        let type: UInt32
        let payload: Range<Int>
    }

    static func read(from data: Data, item: UInt32) -> Int {
        data.withUnsafeBytes { bytes in
            guard let meta = boxes(in: 0..<bytes.count, bytes: bytes).first(where: { $0.type == 0x6d657461 }),
                  meta.payload.count >= 4,
                  let iprp = boxes(in: (meta.payload.lowerBound + 4)..<meta.payload.upperBound, bytes: bytes).first(where: { $0.type == 0x69707270 })
            else { return 1 }
            let children = boxes(in: iprp.payload, bytes: bytes)
            guard let ipco = children.first(where: { $0.type == 0x6970636f }) else { return 1 }
            let properties = boxes(in: ipco.payload, bytes: bytes)
            var turns = 0
            var mirrored = false
            for child in children where child.type == 0x69706d61 {
                for index in associations(in: child.payload, item: item, bytes: bytes)
                    where index > 0 && index <= properties.count {
                    let property = properties[index - 1]
                    guard let offset = property.payload.first else { continue }
                    switch property.type {
                    case 0x69726f74: // irot, counterclockwise quarter turns
                        turns = (turns + Int(bytes[offset] & 3)) % 4
                    case 0x696d6972: // imir, swap top/bottom (0) or left/right (1)
                        turns = ((bytes[offset] & 1 == 0 ? 2 : 0) - turns + 4) % 4
                        mirrored.toggle()
                    default: break
                    }
                }
            }
            return mirrored ? [2, 5, 4, 7][turns] : [1, 8, 3, 6][turns]
        }
    }

    private static func boxes(in range: Range<Int>, bytes: UnsafeRawBufferPointer) -> [Box] {
        var result: [Box] = []
        var cursor = range.lowerBound
        while range.upperBound - cursor >= 8 {
            let size = integer(at: cursor, count: 4, bytes: bytes)
            let type = integer(at: cursor + 4, count: 4, bytes: bytes)
            let header = size == 1 ? 16 : 8
            let available = range.upperBound - cursor
            guard available >= header else { break }
            let length: UInt64
            switch size {
            case 0: length = UInt64(available)
            case 1: length = integer(at: cursor + 8, count: 8, bytes: bytes)
            default: length = size
            }
            guard length >= header, length <= available else { break }
            let end = cursor + Int(length)
            result.append(Box(type: UInt32(type), payload: (cursor + header)..<end))
            cursor = end
        }
        return result
    }

    private static func associations(in range: Range<Int>, item: UInt32, bytes: UnsafeRawBufferPointer) -> [Int] {
        guard range.count >= 8 else { return [] }
        let idWidth = bytes[range.lowerBound] == 0 ? 2 : 4
        let indexWidth = bytes[range.lowerBound + 3] & 1 == 0 ? 1 : 2
        let mask = indexWidth == 1 ? 0x7F : 0x7FFF
        let entries = integer(at: range.lowerBound + 4, count: 4, bytes: bytes)
        var cursor = range.lowerBound + 8
        for _ in 0..<entries {
            guard range.upperBound - cursor > idWidth else { break }
            let id = integer(at: cursor, count: idWidth, bytes: bytes)
            let count = Int(bytes[cursor + idWidth])
            cursor += idWidth + 1
            guard range.upperBound - cursor >= count * indexWidth else { break }
            if id == item {
                return (0..<count).map { Int(integer(at: cursor + $0 * indexWidth, count: indexWidth, bytes: bytes)) & mask }
            }
            cursor += count * indexWidth
        }
        return []
    }

    private static func integer(at offset: Int, count: Int, bytes: UnsafeRawBufferPointer) -> UInt64 {
        bytes[offset..<(offset + count)].reduce(0) { $0 << 8 | UInt64($1) }
    }
}
