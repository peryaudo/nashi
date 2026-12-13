// SPDX-License-Identifier: Apache-2.0
// Unspecified (U39): decoding a keyed archive that lacks a field or an index.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_decode_missing_value(_ r: Recorder) {
    func uid(_ n: Int) -> String { "<dict><key>CF$UID</key><integer>\(n)</integer></dict>" }
    func classEntry(_ names: [String]) -> String {
        let list = names.map { "<string>\($0)</string>" }.joined()
        return "<dict><key>$classes</key><array>\(list)</array><key>$classname</key><string>\(names[0])</string></dict>"
    }
    // bytes, when given, becomes the NS.data of an NSMutableData referred to by NSIndexPathData.
    func run(_ label: String, length: Int?, value: Int? = nil, bytes: [UInt8]? = nil) {
        var fields = "<key>$class</key>" + uid(2)
        if let length { fields += "<key>NSIndexPathLength</key><integer>\(length)</integer>" }
        if let value { fields += "<key>NSIndexPathValue</key><integer>\(value)</integer>" }
        if bytes != nil { fields += "<key>NSIndexPathData</key>" + uid(3) }
        var objects = "<string>$null</string><dict>\(fields)</dict>" + classEntry(["NSIndexPath", "NSObject"])
        if let bytes {
            objects += "<dict><key>$class</key>" + uid(4) + "<key>NS.data</key><data>\(Data(bytes).base64EncodedString())</data></dict>"
            objects += classEntry(["NSMutableData", "NSData", "NSObject"])
        }
        let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict>"
            + "<key>$archiver</key><string>NSKeyedArchiver</string><key>$objects</key><array>\(objects)</array>"
            + "<key>$top</key><dict><key>root</key>" + uid(1) + "</dict><key>$version</key><integer>100000</integer></dict></plist>"
        do {
            let back = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexPath.self, from: Data(xml.utf8))
            r.record(label + ".decoded", back != nil)
            if let back {
                r.record(label + ".length", back.length)
                if back.length >= 0 && back.length <= 4 {
                    r.record(label + ".indexes", (0..<back.length).map { back.index(atPosition: $0) })
                }
            }
        } catch {
            let e = error as NSError
            r.record(label + ".decoded", false)
            r.record(label + ".errorDomain", e.domain)
            r.record(label + ".errorCode", e.code)
        }
    }
    run("controlSingle", length: 1, value: 5)
    run("noValue", length: 1)
    run("noData", length: 2)
    run("noLength", length: nil)
    run("fewerIndexes", length: 3, bytes: [1, 2])
    run("emptyData", length: 2, bytes: [])
}
