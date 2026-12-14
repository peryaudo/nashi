// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private enum ArchiveFieldError: Error {
    case malformed
}

private struct ArchiveFields {
    private static let referenceKey = "probeArchiveReference"
    let objects: [Any]
    let root: Any

    init(_ data: Data) throws {
        guard let xml = String(data: data, encoding: .utf8) else {
            throw ArchiveFieldError.malformed
        }
        // Keep the public plist reader from turning archive UIDs into opaque objects.
        let readableXML = xml.replacingOccurrences(of: "<key>CF$UID</key>",
            with: "<key>" + Self.referenceKey + "</key>")
        let plist = try PropertyListSerialization.propertyList(
            from: Data(readableXML.utf8), options: [], format: nil)
        guard let archive = plist as? [String: Any],
              let objects = archive["$objects"] as? [Any],
              let top = archive["$top"] as? [String: Any],
              let root = top[NSKeyedArchiveRootObjectKey] else {
            throw ArchiveFieldError.malformed
        }
        self.objects = objects
        self.root = root
    }

    private func objectIndex(_ value: Any?) throws -> Int {
        guard let reference = value as? [String: Any],
              let index = reference[Self.referenceKey] as? Int,
              objects.indices.contains(index) else {
            throw ArchiveFieldError.malformed
        }
        return index
    }

    func resolved(_ value: Any, depth: Int = 0) throws -> Any {
        guard depth < 64 else { throw ArchiveFieldError.malformed }
        let next = depth + 1
        if let array = value as? [Any] {
            return try array.map { try resolved($0, depth: next) }
        }
        guard let dictionary = value as? [String: Any] else {
            if let data = value as? Data {
                return ["$type": "data", "base64": data.base64EncodedString()]
            }
            if let date = value as? Date {
                return ["$type": "date", "timeIntervalSinceReferenceDate": date.timeIntervalSinceReferenceDate]
            }
            return value
        }
        if dictionary[Self.referenceKey] != nil {
            let index = try objectIndex(dictionary)
            if index == 0 { return NSNull() }
            return try resolved(objects[index], depth: next)
        }
        if let keys = dictionary["NS.keys"] as? [Any],
           let values = dictionary["NS.objects"] as? [Any] {
            guard keys.count == values.count else { throw ArchiveFieldError.malformed }
            var members: [String: Any] = [:]
            for (key, value) in zip(keys, values) {
                guard let name = try resolved(key, depth: next) as? String,
                      members[name] == nil else { throw ArchiveFieldError.malformed }
                members[name] = try resolved(value, depth: next)
            }
            return try namedMembers(members)
        }
        var members: [String: Any] = [:]
        for (key, value) in dictionary where key != "$class" {
            members[key] = try resolved(value, depth: next)
        }
        if let reference = dictionary["$class"] {
            let index = try objectIndex(reference)
            guard let metadata = objects[index] as? [String: Any],
                  let name = metadata["$classname"] as? String else {
                throw ArchiveFieldError.malformed
            }
            members["$type"] = name
        }
        return members
    }

    private func namedMembers(_ dictionary: [String: Any]) throws -> [String: Any] {
        guard let keys = dictionary["keys"] as? [String: Any],
              let values = dictionary["vals"] as? [String: Any] else { return dictionary }
        let indices = Set(keys.keys).subtracting(["count"])
        guard indices == Set(values.keys).subtracting(["count"]) else {
            throw ArchiveFieldError.malformed
        }
        var members: [String: Any] = [:]
        for index in indices {
            guard let key = keys[index] as? [String: Any],
                  let name = key["valu"] as? String, let value = values[index],
                  members[name] == nil else { throw ArchiveFieldError.malformed }
            members[name] = value
        }
        return members
    }
}

private final class ArchiveFieldsSender: NSObject, URLAuthenticationChallengeSender, Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {}
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {}
}

private func recordArchiveFields(_ archive: Data, label: String, _ r: Recorder) {
    do {
        let graph = try ArchiveFields(archive)
        let object = try graph.resolved(graph.root)
        let json = try JSONSerialization.data(withJSONObject: object,
            options: [.sortedKeys, .withoutEscapingSlashes])
        r.record(label + ".keyedFields", String(data: json, encoding: .utf8))
    } catch {
        r.record(label + ".keyedFields", nil)
    }
}

private func xmlArchive(_ object: NSObject) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(object, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    return archiver.encodedData
}

func probe_Foundation_URLCredential_a_resolved_archive_fields(_ r: Recorder) {
    let credential = URLCredential(user: "archive-user", password: "fixture-password", persistence: .forSession)
    let proxy = URLProtectionSpace(proxyHost: "proxy.example.com", port: 8080,
        type: NSURLProtectionSpaceHTTPSProxy, realm: nil, authenticationMethod: NSURLAuthenticationMethodHTTPDigest)
    recordArchiveFields(xmlArchive(credential), label: "password", r)
    recordArchiveFields(xmlArchive(proxy), label: "httpsProxy", r)

    let space = URLProtectionSpace(host: "archive.example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: nil)
    let url = URL(string: "https://archive.example.com/login")!
    let response = HTTPURLResponse(url: url, statusCode: 401, httpVersion: "HTTP/1.1",
        headerFields: ["X-Fixture": "response"])!
    let error = NSError(domain: NSURLErrorDomain, code: -1012,
        userInfo: [NSLocalizedDescriptionKey: "Fixture error"])
    let sender = ArchiveFieldsSender()
    let cases: [(String, URLCredential?, URLResponse?, NSError?)] = [
        ("absent", nil, nil, nil),
        ("credential", credential, nil, nil),
        ("response", nil, response, nil),
        ("error", nil, nil, error),
        ("all", credential, response, error),
    ]
    for (label, proposedCredential, failureResponse, failureError) in cases {
        let challenge = URLAuthenticationChallenge(protectionSpace: space,
            proposedCredential: proposedCredential, previousFailureCount: 2,
            failureResponse: failureResponse, error: failureError, sender: sender)
        let archive = xmlArchive(challenge)
        recordArchiveFields(archive, label: label, r)
        let decoded = try? NSKeyedUnarchiver.unarchivedObject(
            ofClass: URLAuthenticationChallenge.self, from: archive)
        r.record(label + ".decoded", decoded != nil)
        guard let decoded else { continue }
        let decodedSpace = decoded.protectionSpace
        r.record(label + ".host", decodedSpace.host)
        r.record(label + ".port", decodedSpace.port)
        r.record(label + ".protocol", decodedSpace.protocol)
        r.record(label + ".realm", decodedSpace.realm)
        r.record(label + ".authenticationMethod", decodedSpace.authenticationMethod)
        r.record(label + ".proxyType", decodedSpace.proxyType)
        r.record(label + ".isProxy", decodedSpace.isProxy())
        r.record(label + ".receivesCredentialSecurely", decodedSpace.receivesCredentialSecurely)
        r.record(label + ".failureCount", decoded.previousFailureCount)
        r.record(label + ".hasSender", decoded.sender != nil)
        let proposed = decoded.proposedCredential
        r.record(label + ".hasCredential", proposed != nil)
        r.record(label + ".user", proposed?.user)
        r.record(label + ".password", proposed?.password)
        r.record(label + ".hasPassword", proposed?.hasPassword)
        r.record(label + ".persistence", proposed?.persistence.rawValue)
        let failure = decoded.failureResponse
        let http = failure as? HTTPURLResponse
        r.record(label + ".hasResponse", failure != nil)
        r.record(label + ".responseURL", failure?.url?.absoluteString)
        r.record(label + ".responseStatus", http?.statusCode)
        r.record(label + ".responseHeader", http?.value(forHTTPHeaderField: "X-Fixture"))
        let decodedError = decoded.error as NSError?
        r.record(label + ".hasError", decodedError != nil)
        r.record(label + ".errorDomain", decodedError?.domain)
        r.record(label + ".errorCode", decodedError?.code)
        r.record(label + ".errorDescription", decodedError?.userInfo[NSLocalizedDescriptionKey] as? String)
    }
}
