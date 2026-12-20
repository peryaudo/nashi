// SPDX-License-Identifier: Apache-2.0

import Foundation

final class ForbiddenProtocol: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool {
        fatalError("fixture mode consulted an app protocol")
    }
}

let first = URL(string: "https://first.invalid/items?q=one")!
let second = URL(string: "https://second.invalid/image")!
let missing = URL(string: "https://first.invalid/items?q=two")!

let (text, firstResponse) = try await URLSession.shared.data(from: first)
let firstHTTP = firstResponse as! HTTPURLResponse
precondition(firstHTTP.statusCode == 201)
precondition(firstHTTP.value(forHTTPHeaderField: "X-Fixture") == "first")
precondition(firstHTTP.url == first)
precondition(text == Data("fixture contents".utf8))

let configuration = URLSessionConfiguration.ephemeral
configuration.protocolClasses = [ForbiddenProtocol.self]
let session = URLSession(configuration: configuration)
let (binary, secondResponse) = try await session.data(from: second)
let secondHTTP = secondResponse as! HTTPURLResponse
precondition(secondHTTP.statusCode == 200)
precondition(secondHTTP.value(forHTTPHeaderField: "Content-Type") == "application/octet-stream")
precondition(secondHTTP.url == second)
precondition(binary == Data([0, 255, 13, 10]))

let syncData = try Data(contentsOf: first)
precondition(syncData == text)
let syncNSData = try NSData(contentsOf: second, options: [])
precondition(Data(referencing: syncNSData) == binary)
let syncString = try String(contentsOf: first, encoding: .utf8)
precondition(syncString == "fixture contents")

var post = URLRequest(url: first)
post.httpMethod = "POST"
do {
    _ = try await session.data(for: post)
    fatalError("unmatched method returned a response")
} catch {
    let error = error as NSError
    precondition(error.domain == NSURLErrorDomain)
    precondition(error.localizedDescription.contains("POST \(first.absoluteString)"))
}

do {
    _ = try Data(contentsOf: missing)
    fatalError("missing synchronous URL returned data")
} catch {
    let error = error as NSError
    precondition(error.domain == NSURLErrorDomain)
    precondition(error.userInfo[NSURLErrorFailingURLStringErrorKey] as? String == missing.absoluteString)
    precondition(error.localizedDescription.contains(missing.absoluteString))
}

do {
    _ = try await session.data(from: missing)
    fatalError("missing URL returned a response")
} catch {
    let error = error as NSError
    precondition(error.domain == NSURLErrorDomain)
    precondition(error.userInfo[NSURLErrorFailingURLStringErrorKey] as? String == missing.absoluteString)
    precondition(error.localizedDescription.contains(missing.absoluteString))
    print("missing fixture: \(missing.absoluteString)")
}
print("fixture loads verified")
