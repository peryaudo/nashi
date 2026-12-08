// SPDX-License-Identifier: Apache-2.0
// C10: NSMutableData(contentsOfFile:) of a file of 3 bytes: non-nil, is NSMutableData, and append extends it.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

/// A directory of this probe under NSTemporaryDirectory(), removed first if it is there.
private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

/// The sorted names in a directory.
private func listing(_ dir: String) -> [String] {
    ((try? FileManager.default.contentsOfDirectory(atPath: dir)) ?? []).sorted()
}

/// A path inside a directory.
private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

func probe_Foundation_ValueClasses_c10_inherited_contents_of_file(_ r: Recorder) {
    let dir = freshDir("nashi_probe_ValueClasses_c10_file")
    let path = inside(dir, "f")
    _ = nsd([1, 2, 3]).write(toFile: path, atomically: false)
    let m = NSMutableData(contentsOfFile: path)
    r.record("non_nil", m != nil)
    if let m {
        let o: Any = m
        r.record("is_mutable", o is NSMutableData)
        m.append([4] as [UInt8], length: 1)
        r.record("bytes", bytes(m))
    }
    try? FileManager.default.removeItem(atPath: dir)
}
