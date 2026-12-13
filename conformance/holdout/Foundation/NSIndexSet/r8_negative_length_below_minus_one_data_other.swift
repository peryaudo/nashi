// SPDX-License-Identifier: Apache-2.0
// R8: data record (20, -6), count 1; negative length, packed form.
import Foundation
import ProbeKit

private func IXK_r8_negative_length_below_minus_one_data_other_hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d { s.append(digits[Int(b >> 4)]); s.append(digits[Int(b & 15)]) }
    return s
}
private func IXK_r8_negative_length_below_minus_one_data_other_hexBytes(_ p: UnsafeRawPointer?, _ n: Int) -> String {
    guard let p = p, n > 0 else { return "" }
    return IXK_r8_negative_length_below_minus_one_data_other_hex(Data(bytes: p, count: n))
}
private func IXK_r8_negative_length_below_minus_one_data_other_pack(_ ranges: [(Int, Int)]) -> Data {
    var out = Data()
    func put(_ v: Int) {
        var u = UInt(bitPattern: v)
        while u >= 0x80 { out.append(UInt8(u & 0x7f) | 0x80); u >>= 7 }
        out.append(UInt8(u))
    }
    for (l, n) in ranges { put(l); put(n) }
    return out
}
private func IXK_r8_negative_length_below_minus_one_data_other_ranges(_ s: NSIndexSet) -> [[Int]] {
    var o: [[Int]] = []
    s.enumerateRanges { rg, _ in o.append([rg.location, rg.length]) }
    return o
}
private func IXK_r8_negative_length_below_minus_one_data_other_build(_ ranges: [(Int, Int)]) -> NSMutableIndexSet {
    let m = NSMutableIndexSet()
    for (l, n) in ranges { m.add(in: NSRange(location: l, length: n)) }
    return m
}

final class IXK_r8_negative_length_below_minus_one_data_other_Dec: NSCoder {
    var ints: [String: Int]
    var datas: [String: Data]
    var log: [String] = []
    var failed: [String] = []
    var stored: NSError?
    let fixed: Bool
    var buffers: [UnsafeMutablePointer<UInt8>] = []
    init(ints: [String: Int], datas: [String: Data], error: NSError? = nil, fixed: Bool = false) {
        self.ints = ints; self.datas = datas; self.stored = error; self.fixed = fixed
        super.init()
    }
    deinit { for b in buffers { b.deallocate() } }
    override var allowsKeyedCoding: Bool { true }
    override var error: (any Error)? { stored }
    override func failWithError(_ error: any Error) {
        let ns = error as NSError
        failed.append("\(ns.domain) \(ns.code)")
        if !fixed { stored = ns }
    }
    override func containsValue(forKey key: String) -> Bool {
        log.append("contains \(key)")
        return ints[key] != nil || datas[key] != nil
    }
    override func decodeInteger(forKey key: String) -> Int { log.append("Int \(key)"); return ints[key] ?? 0 }
    override func decodeInt32(forKey key: String) -> Int32 { log.append("Int32 \(key)"); return Int32(truncatingIfNeeded: ints[key] ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { log.append("Int64 \(key)"); return Int64(ints[key] ?? 0) }
    override func decodeBool(forKey key: String) -> Bool { log.append("Bool \(key)"); return false }
    override func decodeDouble(forKey key: String) -> Double { log.append("Double \(key)"); return 0 }
    override func decodeFloat(forKey key: String) -> Float { log.append("Float \(key)"); return 0 }
    override func decodeObject(forKey key: String) -> Any? {
        log.append("object \(key)")
        if let d = datas[key] { return NSData(data: d) }
        return nil
    }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        log.append("bytes \(key)")
        guard let d = datas[key] else { lengthp?.pointee = 0; return nil }
        let p = UnsafeMutablePointer<UInt8>.allocate(capacity: Swift.max(d.count, 1))
        for (i, b) in d.enumerated() { p[i] = b }
        buffers.append(p)
        lengthp?.pointee = d.count
        return UnsafePointer(p)
    }
    override func decodeObject() -> Any? { log.append("decodeObject"); return nil }
    override func decodeData() -> Data? { log.append("decodeData"); return nil }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        log.append("value " + String(cString: type))
    }
}
private func IXK_r8_negative_length_below_minus_one_data_other_decodeLog(_ r: Recorder, _ s: NSIndexSet?, _ coder: IXK_r8_negative_length_below_minus_one_data_other_Dec) {
    r.record("nil", s == nil)
    if let s = s {
        r.record("mutable", s.isKind(of: NSMutableIndexSet.self))
        r.record("count", s.count)
        r.record("ranges", IXK_r8_negative_length_below_minus_one_data_other_ranges(s))
    }
    r.record("requests", coder.log)
    r.record("failed", coder.failed)
    if let e = coder.error as NSError? { r.record("error", ["domain": e.domain, "code": e.code]) }
    else { r.record("error", nil as [String: Any]?) }
}
private func IXK_r8_negative_length_below_minus_one_data_other_rec(_ count: Int, _ ranges: [(Int, Int)]) -> IXK_r8_negative_length_below_minus_one_data_other_Dec {
    if count == 1 {
        return IXK_r8_negative_length_below_minus_one_data_other_Dec(ints: ["NSRangeCount": 1, "NSLocation": ranges[0].0, "NSLength": ranges[0].1], datas: [:])
    }
    if count == 0 {
        return IXK_r8_negative_length_below_minus_one_data_other_Dec(ints: ["NSRangeCount": 0], datas: ["NSRangeData": Data()])
    }
    return IXK_r8_negative_length_below_minus_one_data_other_Dec(ints: ["NSRangeCount": count], datas: ["NSRangeData": IXK_r8_negative_length_below_minus_one_data_other_pack(ranges)])
}
func probe_Foundation_NSIndexSet_r8_negative_length_below_minus_one_data_other(_ r: Recorder) {
    let coder = IXK_r8_negative_length_below_minus_one_data_other_Dec(ints: ["NSRangeCount": 1], datas: ["NSRangeData": IXK_r8_negative_length_below_minus_one_data_other_pack([(20, -6)])])
    let s = NSIndexSet(coder: coder)
    IXK_r8_negative_length_below_minus_one_data_other_decodeLog(r, s, coder)
}
