// SPDX-License-Identifier: Apache-2.0
// F7: init(contentsOf:options: .mappedIfSafe) of an existing file of 5 bytes by file URL: error, length, bytes.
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

func probe_Foundation_ValueClasses_f7_url_read_mapped_if_safe_5(_ r: Recorder) {
    let dir = freshDir("nashi_probe_ValueClasses_f7_url_read_mapped_if_safe_5")
    _ = nsd([4, 3, 2, 1, 0]).write(toFile: inside(dir, "f"), atomically: false)
    var thrown: Error? = nil
    var back: NSData? = nil
    do { back = try NSData(contentsOf: URL(fileURLWithPath: inside(dir, "f")), options: .mappedIfSafe) } catch { thrown = error }
    recordError(r, thrown)
    r.record("length", back?.length)
    r.record("bytes", back.map { bytes($0) })
    try? FileManager.default.removeItem(atPath: dir)
}
