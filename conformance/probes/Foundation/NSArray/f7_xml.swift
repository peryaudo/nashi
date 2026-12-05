// SPDX-License-Identifier: Apache-2.0
// F7: NSArray(contentsOfFile:) of an XML property list the probe writes, an array of two strings.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f7_xml(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f7_xml.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<plist version=\"1.0\">\n<array>\n<string>p</string>\n<string>q</string>\n</array>\n</plist>\n"
    try? Data(xml.utf8).write(to: url)
    let a = NSArray(contentsOfFile: url.path)
    r.record("is_nil", a == nil)
    r.record("texts", a.map { texts($0) })
}
