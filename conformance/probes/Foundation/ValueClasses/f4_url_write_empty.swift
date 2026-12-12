// SPDX-License-Identifier: Apache-2.0
// F4: write(to:options: []) of an empty object to a file URL: error, length read back.
import Foundation
import ProbeKit

private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

private func recordError(_ r: Recorder, _ error: Error?) {
    guard let error else {
        r.record("thrown", false)
        return
    }
    let e = error as NSError
    r.record("thrown", true)
    r.record("domain", e.domain)
    r.record("code", e.code)
}

func probe_Foundation_ValueClasses_f4_url_write_empty(_ r: Recorder) {
    let dir = freshDir("nashi_probe_ValueClasses_f4_url_write_empty")
    var thrown: Error? = nil
    do { try NSData().write(to: URL(fileURLWithPath: inside(dir, "f")), options: []) } catch { thrown = error }
    recordError(r, thrown)
    r.record("length", NSData(contentsOfFile: inside(dir, "f"))?.length)
    try? FileManager.default.removeItem(atPath: dir)
}
