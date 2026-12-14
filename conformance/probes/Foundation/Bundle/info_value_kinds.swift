// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
#if canImport(CoreFoundation)
import CoreFoundation
#endif

private func isBoolean(_ number: NSNumber) -> Bool {
    #if canImport(CoreFoundation)
    return CFGetTypeID(number) == CFBooleanGetTypeID()
    #else
    return String(cString: number.objCType) == "B"
    #endif
}

private func withFixture(_ body: (URL) -> Void) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }
    body(root)
}

private func write(_ data: Data, to file: URL) {
    try! FileManager.default.createDirectory(
        at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: file)
}

private func plist(_ values: [String: Any], to file: URL,
                   format: PropertyListSerialization.PropertyListFormat = .xml) {
    write(try! PropertyListSerialization.data(fromPropertyList: values, format: format, options: 0),
          to: file)
}

private func makeBundle(at root: URL, files: [String] = [],
                        info: [String: Any] = ["CFBundleDevelopmentRegion": "en"]) -> URL {
    let directory = root.appendingPathComponent("Sample.bundle", isDirectory: true)
    plist(info, to: directory.appendingPathComponent("Info.plist"))
    for file in files {
        write(Data("fixture".utf8), to: directory.appendingPathComponent(file))
    }
    return directory
}

func probe_Foundation_Bundle_info_value_kinds(_ r: Recorder) {
    withFixture { root in
        let values: [String: Any] = [
            "Text": "sample", "Integer": 17, "Real": 2.5, "Boolean": true,
            "Date": Date(timeIntervalSinceReferenceDate: 120), "Data": Data([0, 3, 255]),
            "Array": ["one", "two"], "Dictionary": ["field": "value"]
        ]
        let directory = makeBundle(at: root, info: values)
        let bundle = Bundle(path: directory.path)!
        for key in values.keys.sorted() {
            guard let value = bundle.object(forInfoDictionaryKey: key) else {
                r.record(key, nil)
                continue
            }
            r.record(key + "Type", String(describing: type(of: value)))
            if let number = value as? NSNumber {
                if isBoolean(number) {
                    r.record(key, number.boolValue)
                } else if ["f", "d"].contains(String(cString: number.objCType)) {
                    r.record(key, number.doubleValue)
                } else {
                    r.record(key, number.int64Value)
                }
            } else if let date = value as? Date {
                r.record(key, date.timeIntervalSinceReferenceDate)
            } else if let data = value as? Data {
                r.record(key, Array(data).map(Int.init))
            } else if let string = value as? String {
                r.record(key, string)
            } else if let array = value as? [String] {
                r.record(key, array)
            } else if let dictionary = value as? [String: String] {
                r.record(key, dictionary)
            } else {
                r.record(key, nil)
            }
        }
    }
}
