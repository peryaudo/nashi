// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_declared_types(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("abc")
    let path = ns("/tmp/a.b")
    let len: Int = s.length
    let ch: UInt16 = s.character(at: 1)
    let sub: String = s.substring(from: 1)
    let low: String = ns("AbC").lowercased
    let app: String = s.appending("d")
    let last: String = path.lastPathComponent
    let comps: [String] = s.components(separatedBy: "b")
    let pcs: [String] = path.pathComponents
    let found: NSRange = s.range(of: "c")
    let h: Int = s.hash
    let i32: Int32 = ns("-7").intValue
    let iw: Int = ns("-7").integerValue
    let i64: Int64 = ns("-7").longLongValue
    let fl: Float = ns("2.5").floatValue
    let fe: UInt = s.fastestEncoding
    let u8: UnsafePointer<CChar>? = s.utf8String
    let cs: UnsafePointer<CChar>? = s.cString(using: NSUTF8StringEncoding)
    let ext: String? = s.appendingPathExtension("txt")
    let m = NSMutableString(string: "aXa")
    let n: Int = m.replaceOccurrences(of: "a", with: "b", options: [], range: NSRange(location: 0, length: 3))
    _ = h
    _ = fe
    r.record("length", len)
    r.record("character", Int(ch))
    r.record("substring", sub)
    r.record("lowercased", low)
    r.record("appending", app)
    r.record("lastPathComponent", last)
    r.record("components", comps)
    r.record("pathComponents", pcs)
    r.record("range", rng(found))
    r.record("intValue", Int(i32))
    r.record("integerValue", iw)
    r.record("longLongValue", String(i64))
    r.record("floatValue", String(fl))
    withExtendedLifetime(s) {
        r.record("utf8String_nil", u8 == nil)
        r.record("cString_nil", cs == nil)
    }
    r.record("appendingPathExtension", ext ?? "<nil>")
    r.record("replaceOccurrences", n)
}
