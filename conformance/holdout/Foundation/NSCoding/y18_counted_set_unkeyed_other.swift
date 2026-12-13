// SPDX-License-Identifier: Apache-2.0
// Y18: the calls NSCountedSet makes from encode(with:) and init(coder:) on a unkeyed recording coder.
import Foundation
import ProbeKit


private func NSCy18_counted_set_unkeyed_o_text(_ o: Any?) -> String {
    guard let o = o else { return "nil" }
    if let s = o as? NSString { return "String:" + (s as String) }
    if let n = o as? NSNumber { return "Number:\(n.doubleValue)" }
    if let d = o as? NSData { return "Data:" + [UInt8](d as Data).map { String($0) }.joined(separator: ",") }
    if let a = o as? NSArray { return "Array:[" + a.map { NSCy18_counted_set_unkeyed_o_text($0) }.joined(separator: ",") + "]" }
    return "other"
}

private enum NSCy18_counted_set_unkeyed_o_Item {
    case object(Any?)
    case data(Data)
    case bytes([UInt8])
    case value(String, [UInt8])
}

final class NSCy18_counted_set_unkeyed_o_Coder: NSCoder {
    let keyed: Bool
    var encodeLog: [String] = []
    var decodeLog: [String] = []
    private var objects: [String: Any] = [:]
    private var numbers: [String: Double] = [:]
    private var blobs: [String: [UInt8]] = [:]
    private var queue: [NSCy18_counted_set_unkeyed_o_Item] = []
    private var cursor = 0
    private var buffers: [UnsafeMutablePointer<UInt8>] = []
    init(keyed: Bool) { self.keyed = keyed; super.init() }
    deinit { for b in buffers { b.deallocate() } }
    override var allowsKeyedCoding: Bool { keyed }
    override var requiresSecureCoding: Bool { false }

    private func keep(_ bytes: [UInt8]) -> UnsafeMutablePointer<UInt8> {
        let p = UnsafeMutablePointer<UInt8>.allocate(capacity: max(bytes.count, 1))
        for (i, b) in bytes.enumerated() { p[i] = b }
        buffers.append(p)
        return p
    }

    override func encode(_ object: Any?, forKey key: String) {
        encodeLog.append("encode(_:forKey:) " + key + " " + NSCy18_counted_set_unkeyed_o_text(object))
        objects[key] = object
    }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) {
        encodeLog.append("encodeConditionalObject " + key + " " + NSCy18_counted_set_unkeyed_o_text(object))
        objects[key] = object
    }
    override func encode(_ value: Bool, forKey key: String) { encodeLog.append("encode(Bool) " + key + " \(value)"); numbers[key] = value ? 1 : 0 }
    override func encode(_ value: Int, forKey key: String) { encodeLog.append("encode(Int) " + key + " \(value)"); numbers[key] = Double(value) }
    override func encode(_ value: Int32, forKey key: String) { encodeLog.append("encode(Int32) " + key + " \(value)"); numbers[key] = Double(value) }
    override func encode(_ value: Int64, forKey key: String) { encodeLog.append("encode(Int64) " + key + " \(value)"); numbers[key] = Double(value) }
    override func encode(_ value: Float, forKey key: String) { encodeLog.append("encode(Float) " + key + " \(Double(value))"); numbers[key] = Double(value) }
    override func encode(_ value: Double, forKey key: String) { encodeLog.append("encode(Double) " + key + " \(value)"); numbers[key] = value }
    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        let list = bytes.map { Array(UnsafeBufferPointer(start: $0, count: length)) } ?? []
        encodeLog.append("encodeBytes(forKey:) " + key + " \(length) \(list)")
        blobs[key] = list
    }
    override func encode(_ object: Any?) {
        encodeLog.append("encode(_:) " + NSCy18_counted_set_unkeyed_o_text(object))
        queue.append(.object(object))
    }
    override func encode(_ data: Data) {
        encodeLog.append("encode(Data) \([UInt8](data))")
        queue.append(.data(data))
    }
    override func encodeBytes(_ byteaddr: UnsafeRawPointer?, length: Int) {
        let list = byteaddr.map { Array(UnsafeRawBufferPointer(start: $0, count: length)) } ?? []
        encodeLog.append("encodeBytes(length:) \(length) \(list)")
        queue.append(.bytes(list))
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        let code = String(cString: type)
        var size = 0
        var align = 0
        NSGetSizeAndAlignment(type, &size, &align)
        let list = Array(UnsafeRawBufferPointer(start: addr, count: size))
        encodeLog.append("encodeValue " + code + " \(size) \(list)")
        queue.append(.value(code, list))
    }

    override func containsValue(forKey key: String) -> Bool {
        let has = objects[key] != nil || numbers[key] != nil || blobs[key] != nil
        decodeLog.append("containsValue " + key + " \(has)")
        return has
    }
    override func decodeObject(forKey key: String) -> Any? {
        decodeLog.append("decodeObject " + key)
        return objects[key]
    }
    override func decodeObject(of classes: [AnyClass]?, forKey key: String) -> Any? {
        decodeLog.append("decodeObject(of:) " + key)
        return objects[key]
    }
    override func decodeBool(forKey key: String) -> Bool { decodeLog.append("decodeBool " + key); return (numbers[key] ?? 0) != 0 }
    override func decodeInteger(forKey key: String) -> Int { decodeLog.append("decodeInteger " + key); return Int(numbers[key] ?? 0) }
    override func decodeInt32(forKey key: String) -> Int32 { decodeLog.append("decodeInt32 " + key); return Int32(numbers[key] ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { decodeLog.append("decodeInt64 " + key); return Int64(numbers[key] ?? 0) }
    override func decodeDouble(forKey key: String) -> Double { decodeLog.append("decodeDouble " + key); return numbers[key] ?? 0 }
    override func decodeFloat(forKey key: String) -> Float { decodeLog.append("decodeFloat " + key); return Float(numbers[key] ?? 0) }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        decodeLog.append("decodeBytes(forKey:) " + key)
        guard let list = blobs[key] else { lengthp?.pointee = 0; return nil }
        lengthp?.pointee = list.count
        return UnsafePointer(keep(list))
    }

    override func decodeObject() -> Any? {
        guard cursor < queue.count else { decodeLog.append("decodeObject() empty"); return nil }
        let item = queue[cursor]
        cursor += 1
        switch item {
        case .object(let o): decodeLog.append("decodeObject() " + NSCy18_counted_set_unkeyed_o_text(o)); return o
        case .data(let d): decodeLog.append("decodeObject() found data"); return d as NSData
        case .bytes: decodeLog.append("decodeObject() found bytes"); return nil
        case .value(let c, _): decodeLog.append("decodeObject() found value " + c); return nil
        }
    }
    override func decodeData() -> Data? {
        guard cursor < queue.count else { decodeLog.append("decodeData() empty"); return nil }
        let item = queue[cursor]
        cursor += 1
        switch item {
        case .data(let d): decodeLog.append("decodeData() \([UInt8](d))"); return d
        case .object(let o): decodeLog.append("decodeData() found object " + NSCy18_counted_set_unkeyed_o_text(o)); return nil
        case .bytes: decodeLog.append("decodeData() found bytes"); return nil
        case .value(let c, _): decodeLog.append("decodeData() found value " + c); return nil
        }
    }
    override func decodeBytes(withReturnedLength lengthp: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? {
        guard cursor < queue.count else { decodeLog.append("decodeBytes() empty"); lengthp.pointee = 0; return nil }
        let item = queue[cursor]
        cursor += 1
        switch item {
        case .bytes(let list):
            decodeLog.append("decodeBytes() \(list.count) \(list)")
            lengthp.pointee = list.count
            return UnsafeMutableRawPointer(keep(list))
        case .data: decodeLog.append("decodeBytes() found data"); lengthp.pointee = 0; return nil
        case .object: decodeLog.append("decodeBytes() found object"); lengthp.pointee = 0; return nil
        case .value(let c, _): decodeLog.append("decodeBytes() found value " + c); lengthp.pointee = 0; return nil
        }
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer, size: Int) {
        let code = String(cString: type)
        guard cursor < queue.count else { decodeLog.append("decodeValue " + code + " \(size) empty"); return }
        let item = queue[cursor]
        cursor += 1
        if case .value(let c, let list) = item {
            decodeLog.append("decodeValue " + code + " \(size) from " + c + " \(list)")
            for (i, b) in list.enumerated() where i < size { data.storeBytes(of: b, toByteOffset: i, as: UInt8.self) }
        } else {
            decodeLog.append("decodeValue " + code + " \(size) found other item")
        }
    }
}

private func NSCy18_counted_set_unkeyed_o_content(_ o: Any?) -> Any {
    guard let o = o else { return "nil" }
    var out: [String: Any] = [:]
    if let s = o as? NSSet {
        out["is_set"] = true
        out["is_mutable_set"] = o is NSMutableSet
        out["is_counted"] = o is NSCountedSet
        out["members"] = s.allObjects.map { "\($0)" }.sorted()
        if let c = o as? NSCountedSet {
            var counts: [String: Int] = [:]
            for m in c.allObjects { counts["\(m)"] = c.count(for: m) }
            out["counts"] = counts
        }
    } else if let d = o as? NSData {
        out["is_data"] = true
        out["is_mutable_data"] = o is NSMutableData
        out["bytes"] = [UInt8](d as Data).map { Int($0) }
    } else if let d = o as? NSDate {
        out["is_date"] = true
        out["time"] = d.timeIntervalSinceReferenceDate
    } else {
        out["other"] = true
    }
    return out
}

func probe_Foundation_NSCoding_y18_counted_set_unkeyed_other(_ r: Recorder) {
    let coder = NSCy18_counted_set_unkeyed_o_Coder(keyed: false)
    let object: NSCoding = NSCountedSet(array: ["z", "z", "z"])
    object.encode(with: coder)
    r.record("encode_count", coder.encodeLog.count)
    r.record("encode_log", coder.encodeLog)
    let result: Any? = NSCountedSet(coder: coder)
    r.record("decode_count", coder.decodeLog.count)
    r.record("decode_log", coder.decodeLog)
    r.record("result", NSCy18_counted_set_unkeyed_o_content(result))
}
