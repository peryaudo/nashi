// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_archive_attachment(_ r: Recorder) {
    let item = NSExtensionItem()
    item.userInfo = ["k": "v"]
    item.attributedTitle = NSAttributedString(string: "title")
    item.attributedContentText = NSAttributedString(string: "body")
    item.attachments = [NSItemProvider(object: "x" as NSString)]
    do {
        let archive = try NSKeyedArchiver.archivedData(withRootObject: item, requiringSecureCoding: true)
        let copy = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSExtensionItem.self, from: archive)
        r.record("title", copy?.attributedTitle?.string)
        r.record("body", copy?.attributedContentText?.string)
        r.record("info", copy?.userInfo?["k"] as? String)
        r.record("attachments", copy?.attachments?.count)
    } catch {
        let error = error as NSError
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
