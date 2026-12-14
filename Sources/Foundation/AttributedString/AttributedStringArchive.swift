// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSAttributedString.md, Archiving oracle answers W1–W15.

extension Attributes {
    func archiveDictionary(names: inout [NSString: NSString]) -> NSDictionary {
        let entries = sorted { $0.key.units.lexicographicallyPrecedes($1.key.units) }
        let keys: [any NSCopying] = entries.map { entry in
            if let name = names[entry.key] { return name }
            names[entry.key] = entry.key
            return entry.key
        }
        return NSDictionary(objects: entries.map(\.value), forKeys: keys)
    }

    fileprivate init?(archive dictionary: NSDictionary) {
        self.init()
        for (key, value) in dictionary {
            guard let name = key as? NSString else { return nil }
            self[name] = value
        }
    }
}

extension AttributeRuns {
    init?(archive coder: NSCoder, length: Int) {
        self.init(length: 0, values: [:])
        guard coder.error == nil else { return nil }
        if length == 0 { return }

        let classes: [AnyClass] = [NSDictionary.self, NSArray.self, NSString.self, NSNumber.self, NSURL.self]
        let enclosing = coder.allowedClasses?.compactMap { $0.base as? AnyClass } ?? []
        let attributes = coder.decodeObject(of: classes + enclosing, forKey: "NSAttributes")
        guard coder.error == nil else { return nil }
        if !coder.containsValue(forKey: "NSAttributeInfo") {
            guard let dictionary = attributes as? NSDictionary,
                  let values = Attributes(archive: dictionary) else { return nil }
            append(length: length, values: values)
            return
        }

        guard let dictionaries = attributes as? NSArray,
              let info = coder.decodeObject(of: NSData.self, forKey: "NSAttributeInfo"),
              coder.error == nil else { return nil }
        let bytes = UnsafeRawBufferPointer(start: info.bytes, count: info.length)
        var remaining = length
        var cursor = bytes.makeIterator()
        var decoded: [Attributes] = []
        for entry in dictionaries {
            guard let dictionary = entry as? NSDictionary,
                  let values = Attributes(archive: dictionary) else { return nil }
            decoded.append(values)
        }
        while remaining > 0 {
            guard let count = readArchiveInteger(&cursor), count > 0, count <= remaining,
                  let slot = readArchiveInteger(&cursor), slot < decoded.count else { return nil }
            append(length: count, values: decoded[slot])
            remaining -= count
        }
        guard cursor.next() == nil else { return nil }
    }
}

internal func appendArchiveInteger(_ value: Int, to bytes: inout [UInt8]) {
    var remaining = value
    while remaining >= 128 {
        bytes.append(UInt8(remaining & 127) | 128)
        remaining >>= 7
    }
    bytes.append(UInt8(remaining))
}

private func readArchiveInteger(_ cursor: inout UnsafeRawBufferPointer.Iterator) -> Int? {
    var result = 0
    for shift in stride(from: 0, to: Int.bitWidth - 1, by: 7) {
        guard let byte = cursor.next() else { return nil }
        let bits = Int(byte & 127)
        guard bits <= Int.max >> shift else { return nil }
        result |= bits << shift
        if byte < 128 { return result }
    }
    return nil
}
