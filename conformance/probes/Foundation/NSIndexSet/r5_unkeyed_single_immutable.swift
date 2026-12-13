// SPDX-License-Identifier: Apache-2.0
// R5: encode(with:) of immutable single to an unkeyed recording coder: the calls.
import Foundation
import ProbeKit

private func IXK_r5_unkeyed_single_immutable_hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d { s.append(digits[Int(b >> 4)]); s.append(digits[Int(b & 15)]) }
    return s
}
private func IXK_r5_unkeyed_single_immutable_hexBytes(_ p: UnsafeRawPointer?, _ n: Int) -> String {
    guard let p = p, n > 0 else { return "" }
    return IXK_r5_unkeyed_single_immutable_hex(Data(bytes: p, count: n))
}
private func IXK_r5_unkeyed_single_immutable_pack(_ ranges: [(Int, Int)]) -> Data {
    var out = Data()
    func put(_ v: Int) {
        var u = UInt(bitPattern: v)
        while u >= 0x80 { out.append(UInt8(u & 0x7f) | 0x80); u >>= 7 }
        out.append(UInt8(u))
    }
    for (l, n) in ranges { put(l); put(n) }
    return out
}
private func IXK_r5_unkeyed_single_immutable_ranges(_ s: NSIndexSet) -> [[Int]] {
    var o: [[Int]] = []
    s.enumerateRanges { rg, _ in o.append([rg.location, rg.length]) }
    return o
}
private func IXK_r5_unkeyed_single_immutable_build(_ ranges: [(Int, Int)]) -> NSMutableIndexSet {
    let m = NSMutableIndexSet()
    for (l, n) in ranges { m.add(in: NSRange(location: l, length: n)) }
    return m
}

private func IXK_r5_unkeyed_single_immutable_describe(_ object: Any?) -> String {
    guard let object = object else { return "nil" }
    if let d = object as? Data { return "data:" + IXK_r5_unkeyed_single_immutable_hex(d) }
    if let n = object as? NSNumber { return "number:" + n.stringValue }
    if object is String { return "string" }
    return "other"
}
final class IXK_r5_unkeyed_single_immutable_Enc: NSCoder {
    var log: [String] = []
    let keyed: Bool
    init(keyed: Bool) { self.keyed = keyed; super.init() }
    override var allowsKeyedCoding: Bool { keyed }
    override func encode(_ value: Int, forKey key: String) { log.append("Int \(key) \(value)") }
    override func encode(_ value: Int32, forKey key: String) { log.append("Int32 \(key) \(value)") }
    override func encode(_ value: Int64, forKey key: String) { log.append("Int64 \(key) \(value)") }
    override func encode(_ value: Bool, forKey key: String) { log.append("Bool \(key) \(value)") }
    override func encode(_ value: Double, forKey key: String) { log.append("Double \(key) \(value)") }
    override func encode(_ value: Float, forKey key: String) { log.append("Float \(key) \(value)") }
    override func encode(_ object: Any?, forKey key: String) { log.append("object \(key) " + IXK_r5_unkeyed_single_immutable_describe(object)) }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { log.append("conditional \(key) " + IXK_r5_unkeyed_single_immutable_describe(object)) }
    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        log.append("bytes \(key) \(length) " + IXK_r5_unkeyed_single_immutable_hexBytes(bytes, length))
    }
    override func encode(_ object: Any?) { log.append("encode " + IXK_r5_unkeyed_single_immutable_describe(object)) }
    override func encode(_ data: Data) { log.append("encodeData " + IXK_r5_unkeyed_single_immutable_hex(data)) }
    override func encodeConditionalObject(_ object: Any?) { log.append("conditional " + IXK_r5_unkeyed_single_immutable_describe(object)) }
    override func encodeBytes(_ bytes: UnsafeRawPointer?, length: Int) {
        log.append("bytes \(length) " + IXK_r5_unkeyed_single_immutable_hexBytes(bytes, length))
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        let t = String(cString: type)
        var v = ""
        switch t {
        case "q", "Q", "l", "L": v = String(addr.loadUnaligned(as: Int64.self))
        case "i", "I": v = String(addr.loadUnaligned(as: Int32.self))
        case "s", "S": v = String(addr.loadUnaligned(as: Int16.self))
        case "c", "C", "B": v = String(addr.loadUnaligned(as: Int8.self))
        default: v = "?"
        }
        log.append("value \(t) \(v)")
    }
}
func probe_Foundation_NSIndexSet_r5_unkeyed_single_immutable(_ r: Recorder) {
    let set: NSIndexSet = NSIndexSet(indexSet: IXK_r5_unkeyed_single_immutable_build([(128, 129)]) as NSIndexSet as IndexSet)
    let coder = IXK_r5_unkeyed_single_immutable_Enc(keyed: false)
    set.encode(with: coder)
    r.record("allows_keyed", coder.allowsKeyedCoding)
    r.record("log", coder.log)
}
