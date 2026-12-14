// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_disposition_filename(_ r: Recorder) {
    let url = URL(string: "https://example.com/download")!
    let dispositions = [
        #"attachment; filename="report.pdf""#, "attachment; filename=report.pdf",
        #"inline; filename="a/b/c.txt""#, #"attachment; filename="../x.txt""#,
        #"attachment; filename="""#, "attachment; filename*=UTF-8''%E2%9C%93.txt",
        #"attachment; FILENAME="up.txt""#, "attachment", #"attachment; filename="a\"b.txt""#,
    ]
    for (index, disposition) in dispositions.enumerated() {
        let bare = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Disposition": disposition])
        let typed = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Disposition": disposition, "Content-Type": "text/plain"])
        r.record("case\(index)", [bare?.suggestedFilename, typed?.suggestedFilename])
    }
}
