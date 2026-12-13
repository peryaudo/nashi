// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_foreign_archive_inline_prefix_secure(_ r: Recorder) {
    enum Field {
        case int(Int), bool(Bool), real(Double), null, string(String), url(String), headers([(String, String)]), data(Data)
    }
    let partition = "part"
    let positional: [(String, Field)] = [
        ("$0", .int(2)),
        ("$1", .int(9)),
        ("$2", .int(22)),
        ("__nsurlrequest_proto_prop_obj_0", .bool(true)),
        ("__nsurlrequest_proto_prop_obj_1", .url("https://example.com/p?q=1")),
        ("__nsurlrequest_proto_prop_obj_2", .real(12.5)),
        ("__nsurlrequest_proto_prop_obj_3", .int(2)),
        ("__nsurlrequest_proto_prop_obj_4", .url("https://example.com/doc")),
        ("__nsurlrequest_proto_prop_obj_5", .bool(false)),
        ("__nsurlrequest_proto_prop_obj_6", .int(462)),
        ("__nsurlrequest_proto_prop_obj_7", .null),
        ("__nsurlrequest_proto_prop_obj_8", .null),
        ("__nsurlrequest_proto_prop_obj_9", .bool(false)),
        ("__nsurlrequest_proto_prop_obj_10", .bool(false)),
        ("__nsurlrequest_proto_prop_obj_11", .int(0)),
        ("__nsurlrequest_proto_prop_obj_12", .real(0)),
        ("__nsurlrequest_proto_prop_obj_13", .real(0)),
        ("__nsurlrequest_proto_prop_obj_14", .int(2)),
        ("__nsurlrequest_proto_prop_obj_15", .int(-1)),
        ("__nsurlrequest_proto_prop_obj_16", .null),
        ("__nsurlrequest_proto_prop_obj_17", .int(2)),
        ("__nsurlrequest_proto_prop_obj_18", .string("PATCH")),
        ("__nsurlrequest_proto_prop_obj_19", .headers([("Accept", "text/plain,application/json"), ("X-Test", "v")])),
        ("__nsurlrequest_proto_prop_obj_20", .data(Data([0, 1, 254, 255]))),
        ("__nsurlrequest_proto_prop_obj_21", .null),
        ("__nsurlrequest_proto_props", .null),
    ]
    var table: [String] = ["<string>$null</string>", ""]
    func escape(_ s: String) -> String {
        var out = ""
        for c in s.unicodeScalars {
            switch c {
            case "&": out += "&amp;"
            case "<": out += "&lt;"
            case ">": out += "&gt;"
            case "\r": out += "&#13;"
            case "\n": out += "&#10;"
            default: out.unicodeScalars.append(c)
            }
        }
        return out
    }
    func uid(_ n: Int) -> String { "<dict><key>CF$UID</key><integer>\(n)</integer></dict>" }
    func add(_ xml: String) -> String {
        table.append(xml)
        return uid(table.count - 1)
    }
    func text(_ s: String) -> String { add("<string>" + escape(s) + "</string>") }
    func classRecord(_ names: [String]) -> String {
        add("<dict><key>$classes</key><array>" + names.map { "<string>\($0)</string>" }.joined()
            + "</array><key>$classname</key><string>\(names[0])</string></dict>")
    }
    func scalar(_ f: Field) -> String {
        switch f {
        case .int(let v): return "<integer>\(v)</integer>"
        case .bool(let v): return v ? "<true/>" : "<false/>"
        case .real(let v): return "<real>\(v)</real>"
        default: return ""
        }
    }
    func reference(_ f: Field) -> String {
        switch f {
        case .int, .bool, .real: return add(scalar(f))
        case .null: return uid(0)
        case .string(let s): return text(s)
        case .data(let d): return add("<data>" + d.base64EncodedString() + "</data>")
        case .url(let s):
            let relative = text(s)
            let cls = classRecord(["NSURL", "NSObject"])
            return add("<dict><key>$class</key>\(cls)<key>NS.base</key>\(uid(0))<key>NS.relative</key>\(relative)</dict>")
        case .headers(let pairs):
            let list = Dictionary(uniqueKeysWithValues: pairs.map { ($0.0, [$0.1]) })
            let inner = (try? PropertyListSerialization.data(fromPropertyList: list, format: .binary, options: 0)) ?? Data()
            var keys: [String] = [], values: [String] = []
            for (k, v) in pairs + [("__hhaa__", "\r\n\r\n" + inner.base64EncodedString())] {
                keys.append(text(k))
                values.append(text(v))
            }
            let cls = classRecord(["NSMutableDictionary", "NSDictionary", "NSObject"])
            return add("<dict><key>$class</key>\(cls)<key>NS.keys</key><array>\(keys.joined())</array>"
                + "<key>NS.objects</key><array>\(values.joined())</array></dict>")
        }
    }
    // The three prefix integers are inline. Their unused table entries stay, so every other
    // byte is that of the fixture with a referenced prefix.
    var root = ""
    for (key, field) in positional {
        let referenced = reference(field)
        let inline = ["$0", "$1", "$2"].contains(key)
        root += "<key>\(key)</key>" + (inline ? scalar(field) : referenced)
    }
    // Named numbers and flags are stored in the request's own dictionary.
    let flags = ["allowOnlyPartitionedCookies", "allowPrivateAccessTokensForThirdParty", "allowsPersistentDNS",
                 "blockTrackers", "failInsecureLoadWithHTTPSDNSRecord", "ignoreHSTS", "isWebSearchContent",
                 "knownTracker", "preventHSTSStorage", "privacyProxyFailClosed",
                 "privacyProxyFailClosedForUnreachableHosts", "privacyProxyFailClosedForUnreachableNonMainHosts",
                 "privacyProxyStrictFailClosed", "prohibitPrivacyProxy", "requiresShortConnectionTimeout",
                 "schemeWasUpgradedDueToDynamicHSTS", "unsafeAllowedInEarlyData", "useEnhancedPrivacyMode"]
    var named: [(String, Field)] = flags.map { ($0, .bool(false)) }
    named += [("allowedProtocolTypes", .int(0)), ("allowsConstrainedNetworkAccess", .int(0)),
              ("allowsExpensiveNetworkAccess", .int(2)), ("allowsUCA", .int(0)),
              ("requiresDNSSECValidation", .int(0)), ("assumesHTTP3Capable", .bool(true)),
              ("attribution", .int(1)), ("payloadTransmissionTimeout", .real(0)), ("startTimeoutTime", .real(0))]
    for (key, field) in named { root += "<key>\(key)</key>" + scalar(field) }
    for key in ["boundInterfaceIdentifier", "contentDispositionEncodingFallbackArray", "trackerContext"] {
        root += "<key>\(key)</key>" + uid(0)
    }
    root += "<key>cookiePartitionIdentifier</key>" + text(partition)
    let rootClass = classRecord(["NSMutableURLRequest", "NSURLRequest", "NSObject"])
    table[1] = "<dict><key>$class</key>" + rootClass + root + "</dict>"
    let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict>"
        + "<key>$archiver</key><string>NSKeyedArchiver</string><key>$objects</key><array>" + table.joined()
        + "</array><key>$top</key><dict><key>root</key>" + uid(1) + "</dict>"
        + "<key>$version</key><integer>100000</integer></dict></plist>"
    let data = Data(xml.utf8)
    func describe(_ d: NSURLRequest) {
        r.record("class_isMutable", d is NSMutableURLRequest)
        r.record("url", d.url?.absoluteString)
        r.record("method", d.httpMethod)
        r.record("headers", d.allHTTPHeaderFields)
        r.record("body", d.httpBody.map { Array($0).map(Int.init) })
        r.record("timeout", (d.timeoutInterval * 1e6).rounded() / 1e6)
        r.record("cachePolicy", Int(d.cachePolicy.rawValue))
        r.record("mainDocumentURL", d.mainDocumentURL?.absoluteString)
        r.record("cellular", d.allowsCellularAccess)
        r.record("expensive", d.allowsExpensiveNetworkAccess)
        r.record("cookies", d.httpShouldHandleCookies)
        r.record("pipelining", d.httpShouldUsePipelining)
        r.record("serviceType", Int(d.networkServiceType.rawValue))
        r.record("attribution", Int(d.attribution.rawValue))
        r.record("partition", d.cookiePartitionIdentifier)
        r.record("http3", d.assumesHTTP3Capable)
    }
    do {
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURLRequest.self, from: data)
        r.record("decodedNil", decoded == nil)
        if let d = decoded { describe(d) }
    } catch {
        r.record("threwDomain", (error as NSError).domain)
        r.record("threwCode", (error as NSError).code)
    }
}
