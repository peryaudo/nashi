// SPDX-License-Identifier: Apache-2.0
// X3: bytes to NSMutableData, append, subdata, Base64, decode, write, read: isEqual(to:) with the subdata.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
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

func probe_Foundation_ValueClasses_x3_chain(_ r: Recorder) {
    let dir = freshDir("nashi_probe_ValueClasses_x3_chain")
    let m = nsm([1, 2, 3])
    m.append([4, 5, 6] as [UInt8], length: 3)
    let sub = m.subdata(with: NSRange(location: 1, length: 4))
    let text = (sub as NSData).base64EncodedString()
    let decoded = NSData(base64Encoded: text, options: [])
    let path = inside(dir, "f")
    r.record("written", decoded?.write(toFile: path, atomically: true))
    let back = NSData(contentsOfFile: path)
    r.record("equal", back?.isEqual(to: sub))
    r.record("text", text)
    try? FileManager.default.removeItem(atPath: dir)
}
